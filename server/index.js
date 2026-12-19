'use strict';

/**
 * MediTrack backend
 * - REST API built with Node.js + Express
 * - User accounts (scrypt password hashing) and bearer-token sessions
 * - Each user's data is stored separately in a JSON file database (data.json)
 */

const express = require('express');
const cors = require('cors');
const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');

const PORT = process.env.PORT || 3000;
const DB_FILE = process.env.DB_FILE || path.join(__dirname, 'data.json');

// ---------------------------------------------------------------------------
// Tiny file database
// ---------------------------------------------------------------------------
let db = { users: [], sessions: {}, data: {} };

if (fs.existsSync(DB_FILE)) {
  try {
    db = JSON.parse(fs.readFileSync(DB_FILE, 'utf8'));
  } catch (e) {
    console.error('Could not read the database file, starting empty:', e.message);
  }
}

function save() {
  const tmp = DB_FILE + '.tmp';
  fs.writeFileSync(tmp, JSON.stringify(db, null, 2));
  fs.renameSync(tmp, DB_FILE);
}

function userData(userId) {
  if (!db.data[userId]) {
    db.data[userId] = { appointments: [], medications: [], taken: {}, profile: {} };
  }
  return db.data[userId];
}

// ---------------------------------------------------------------------------
// Auth helpers
// ---------------------------------------------------------------------------
function hashPassword(password, salt) {
  return crypto.scryptSync(password, salt, 64).toString('hex');
}

function createSession(userId) {
  const token = crypto.randomBytes(32).toString('hex');
  db.sessions[token] = userId;
  return token;
}

function publicUser(u) {
  return { id: u.id, name: u.name, email: u.email };
}

function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  const userId = db.sessions[token];
  if (!userId) return res.status(401).json({ error: 'Not logged in' });
  req.userId = userId;
  req.data = userData(userId);
  next();
}

// ---------------------------------------------------------------------------
// Validation helpers
// ---------------------------------------------------------------------------
const isStr = (v) => typeof v === 'string';
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const TIME_RE = /^\d{2}:\d{2}$/;

function validAppointment(a) {
  return !!a && isStr(a.id) && a.id !== '' && isStr(a.doctor) && a.doctor !== '' &&
    isStr(a.specialty) && isStr(a.dateTime) && !isNaN(Date.parse(a.dateTime));
}

function cleanAppointment(a) {
  return {
    id: a.id,
    doctor: a.doctor,
    specialty: a.specialty,
    dateTime: a.dateTime,
    notes: isStr(a.notes) ? a.notes : '',
    done: a.done === true,
  };
}

function validMedication(m) {
  return !!m && isStr(m.id) && m.id !== '' && isStr(m.name) && m.name !== '' &&
    Array.isArray(m.times) && m.times.length > 0 && m.times.every((t) => isStr(t) && TIME_RE.test(t));
}

function cleanMedication(m) {
  return {
    id: m.id,
    name: m.name,
    dosage: isStr(m.dosage) ? m.dosage : '',
    times: m.times,
    pillsLeft: Number.isInteger(m.pillsLeft) ? m.pillsLeft : null,
  };
}

function cleanProfile(p) {
  p = p || {};
  return {
    name: isStr(p.name) ? p.name : '',
    bloodType: isStr(p.bloodType) ? p.bloodType : '',
    allergies: isStr(p.allergies) ? p.allergies : '',
    darkMode: p.darkMode === true,
  };
}

function sameTime(a, b) {
  return Date.parse(a) === Date.parse(b);
}

// ---------------------------------------------------------------------------
// App + middleware
// ---------------------------------------------------------------------------
const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()}  ${req.method} ${req.url}`);
  next();
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', time: new Date().toISOString() });
});

// ---------------------------------------------------------------------------
// Auth routes
// ---------------------------------------------------------------------------
app.post('/api/auth/register', (req, res) => {
  const { name = '', email = '', password = '' } = req.body || {};
  const mail = String(email).trim().toLowerCase();
  if (!/^\S+@\S+\.\S+$/.test(mail)) return res.status(400).json({ error: 'Please enter a valid email.' });
  if (String(password).length < 6) return res.status(400).json({ error: 'Password must be at least 6 characters.' });
  if (db.users.some((u) => u.email === mail)) return res.status(409).json({ error: 'This email is already registered.' });

  const salt = crypto.randomBytes(16).toString('hex');
  const user = {
    id: crypto.randomUUID(),
    name: String(name).trim(),
    email: mail,
    salt,
    passHash: hashPassword(String(password), salt),
  };
  db.users.push(user);
  userData(user.id).profile = cleanProfile({ name: user.name });
  const token = createSession(user.id);
  save();
  res.status(201).json({ token, user: publicUser(user) });
});

app.post('/api/auth/login', (req, res) => {
  const { email = '', password = '' } = req.body || {};
  const mail = String(email).trim().toLowerCase();
  const user = db.users.find((u) => u.email === mail);
  if (!user) return res.status(401).json({ error: 'Wrong email or password.' });

  const attempt = Buffer.from(hashPassword(String(password), user.salt), 'hex');
  const real = Buffer.from(user.passHash, 'hex');
  if (attempt.length !== real.length || !crypto.timingSafeEqual(attempt, real)) {
    return res.status(401).json({ error: 'Wrong email or password.' });
  }
  const token = createSession(user.id);
  save();
  res.json({ token, user: publicUser(user) });
});

app.get('/api/auth/me', requireAuth, (req, res) => {
  const user = db.users.find((u) => u.id === req.userId);
  res.json({ user: publicUser(user) });
});

// ---------------------------------------------------------------------------
// Appointments
// ---------------------------------------------------------------------------
app.get('/api/appointments', requireAuth, (req, res) => {
  res.json(req.data.appointments);
});

app.post('/api/appointments', requireAuth, (req, res) => {
  if (!validAppointment(req.body)) return res.status(400).json({ error: 'Invalid appointment.' });
  const appt = cleanAppointment(req.body);
  const clash = req.data.appointments.some(
    (a) => a.id !== appt.id && !a.done && sameTime(a.dateTime, appt.dateTime)
  );
  if (clash) return res.status(409).json({ error: 'You already have an appointment at that time.' });

  const i = req.data.appointments.findIndex((a) => a.id === appt.id);
  if (i >= 0) req.data.appointments[i] = appt;
  else req.data.appointments.push(appt);
  save();
  res.status(201).json(appt);
});

app.patch('/api/appointments/:id', requireAuth, (req, res) => {
  const appt = req.data.appointments.find((a) => a.id === req.params.id);
  if (!appt) return res.status(404).json({ error: 'Appointment not found.' });
  if (typeof req.body.done === 'boolean') appt.done = req.body.done;
  save();
  res.json(appt);
});

app.delete('/api/appointments/:id', requireAuth, (req, res) => {
  req.data.appointments = req.data.appointments.filter((a) => a.id !== req.params.id);
  save();
  res.json({ ok: true });
});

// ---------------------------------------------------------------------------
// Medications and doses
// ---------------------------------------------------------------------------
app.get('/api/medications', requireAuth, (req, res) => {
  res.json(req.data.medications);
});

app.post('/api/medications', requireAuth, (req, res) => {
  if (!validMedication(req.body)) return res.status(400).json({ error: 'Invalid medicine.' });
  const med = cleanMedication(req.body);
  const i = req.data.medications.findIndex((m) => m.id === med.id);
  if (i >= 0) req.data.medications[i] = med;
  else req.data.medications.push(med);
  save();
  res.status(201).json(med);
});

app.delete('/api/medications/:id', requireAuth, (req, res) => {
  req.data.medications = req.data.medications.filter((m) => m.id !== req.params.id);
  save();
  res.json({ ok: true });
});

// Mark one dose (medicine + time) as taken / not taken on a given day.
app.put('/api/doses', requireAuth, (req, res) => {
  const { date, key, taken } = req.body || {};
  if (!isStr(date) || !DATE_RE.test(date) || !isStr(key) || key === '' || typeof taken !== 'boolean') {
    return res.status(400).json({ error: 'Invalid dose.' });
  }
  const set = new Set(req.data.taken[date] || []);
  if (taken) set.add(key);
  else set.delete(key);
  req.data.taken[date] = [...set];
  save();
  res.json({ ok: true });
});

// ---------------------------------------------------------------------------
// Profile
// ---------------------------------------------------------------------------
app.get('/api/profile', requireAuth, (req, res) => {
  res.json(cleanProfile(req.data.profile));
});

app.put('/api/profile', requireAuth, (req, res) => {
  req.data.profile = cleanProfile(req.body);
  save();
  res.json(req.data.profile);
});

// ---------------------------------------------------------------------------
// Full sync (used after login and for "Sync now" in the app)
// ---------------------------------------------------------------------------
app.get('/api/sync', requireAuth, (req, res) => {
  res.json({
    appointments: req.data.appointments,
    medications: req.data.medications,
    taken: req.data.taken,
    profile: cleanProfile(req.data.profile),
  });
});

app.put('/api/sync', requireAuth, (req, res) => {
  const body = req.body || {};
  const taken = {};
  if (body.taken && typeof body.taken === 'object') {
    for (const [date, keys] of Object.entries(body.taken)) {
      if (DATE_RE.test(date) && Array.isArray(keys)) taken[date] = keys.filter(isStr);
    }
  }
  req.data.appointments = (Array.isArray(body.appointments) ? body.appointments : [])
    .filter(validAppointment).map(cleanAppointment);
  req.data.medications = (Array.isArray(body.medications) ? body.medications : [])
    .filter(validMedication).map(cleanMedication);
  req.data.taken = taken;
  req.data.profile = cleanProfile(body.profile);
  save();
  res.json({ ok: true });
});

// ---------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------
app.use((req, res) => res.status(404).json({ error: 'Not found' }));
app.use((err, req, res, next) => {
  console.error(err);
  res.status(400).json({ error: 'Bad request' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`\nMediTrack server running on port ${PORT}`);
  console.log('Enter one of these addresses in the app:');
  for (const list of Object.values(os.networkInterfaces())) {
    for (const i of list || []) {
      if (i.family === 'IPv4' && !i.internal) console.log(`  http://${i.address}:${PORT}`);
    }
  }
  console.log('(Android emulator: http://10.0.2.2:' + PORT + ')\n');
});
