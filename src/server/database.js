const fs = require('node:fs');
const path = require('node:path');
const Database = require('better-sqlite3');

const root = path.resolve(__dirname, '..', '..');
const dataDirectory = path.resolve(process.env.TA_DATA_DIR || path.join(root, 'data'));
fs.mkdirSync(dataDirectory, { recursive: true });

const db = new Database(path.join(dataDirectory, 'teacher-assistant.sqlite'));
db.pragma('foreign_keys = ON');
db.pragma('journal_mode = WAL');
db.pragma('busy_timeout = 5000');

const migration = path.join(root, 'database', 'migrations', '001_initial.sql');
const schema = fs.readFileSync(migration, 'utf8');
const currentVersion = db.pragma('user_version', { simple: true });
if (currentVersion < 1) {
  db.transaction(() => {
    db.exec(schema);
    db.pragma('user_version = 1');
  })();
}
const currentVersionAfterInitial = db.pragma('user_version', { simple: true });
if (currentVersionAfterInitial < 2) {
  const migrationPath = path.join(root, 'database', 'migrations', '002_actual_lesson_content.sql');
  const migrationSql = fs.readFileSync(migrationPath, 'utf8');
  db.transaction(() => {
    db.exec(migrationSql);
    db.pragma('user_version = 2');
  })();
}
const currentVersionAfterLessonContent = db.pragma('user_version', { simple: true });
if (currentVersionAfterLessonContent < 3) {
  const migrationPath = path.join(root, 'database', 'migrations', '003_checkpoint_assessments.sql');
  const migrationSql = fs.readFileSync(migrationPath, 'utf8');
  db.transaction(() => {
    db.exec(migrationSql);
    db.pragma('user_version = 3');
  })();
}
const currentVersionAfterCheckpoints = db.pragma('user_version', { simple: true });
if (currentVersionAfterCheckpoints < 4) {
  const migrationPath = path.join(root, 'database', 'migrations', '004_student_trait_profiles.sql');
  const migrationSql = fs.readFileSync(migrationPath, 'utf8');
  db.transaction(() => {
    db.exec(migrationSql);
    db.pragma('user_version = 4');
  })();
}
const currentVersionAfterStudentTraits = db.pragma('user_version', { simple: true });
if (currentVersionAfterStudentTraits < 5) {
  const migrationPath = path.join(root, 'database', 'migrations', '005_class_feedback.sql');
  const migrationSql = fs.readFileSync(migrationPath, 'utf8');
  db.transaction(() => {
    db.exec(migrationSql);
    db.pragma('user_version = 5');
  })();
}

const seedPrograms = db.prepare('INSERT OR IGNORE INTO programs (id, block_code, name) VALUES (?, ?, ?)');
db.transaction(() => {
  for (const [id, block, name] of [
    ['scratch', 'coding', 'Scratch'],
    ['gamemaker', 'coding', 'GameMaker'],
    ['python', 'coding', 'Python'],
    ['web', 'coding', 'Lập trình web'],
    ['robotics-pre', 'robotics', 'Robotics · PRE'],
    ['robotics-arm', 'robotics', 'Robotics · ARM'],
    ['robotics-semi', 'robotics', 'Robotics · SEMI'],
  ]) seedPrograms.run(id, block, name);
})();

const checkpointCriteria = [
  ['self_learning', 'Kiến thức tự học'],
  ['class_knowledge', 'Kiến thức đã học tại lớp'],
  ['communication', 'Giao tiếp / hợp tác'],
  ['computer_use', 'Sử dụng máy tính'],
  ['problem_solving', 'Giải quyết vấn đề'],
  ['creativity', 'Sáng tạo'],
  ['computational_thinking', 'Tư duy máy tính'],
  ['home_practice', 'Luyện tập về nhà'],
  ['class_learning', 'Học tập trên lớp'],
];
db.transaction(() => {
  const insertVersion = db.prepare(`INSERT OR IGNORE INTO rubric_versions(id,program_id,level_code,assessment_kind,version,name)
    VALUES(?,?,?,'checkpoint',1,?)`);
  const getVersion = db.prepare(`SELECT id FROM rubric_versions WHERE program_id=? AND level_code=? AND assessment_kind='checkpoint' AND version=1`);
  const insertCriterion = db.prepare(`INSERT OR IGNORE INTO rubric_criteria(id,rubric_version_id,criterion_key,label,max_score,weight,position)
    VALUES(?,?,?,?,5,1,?)`);
  const programs = db.prepare('SELECT id,name FROM programs WHERE active=1').all();
  for (const program of programs) for (const level of ['B', 'A', 'I']) {
    const rubricId = `rubric-${program.id}-${level}-checkpoint-v1`;
    insertVersion.run(rubricId, program.id, level, `${program.name} cấp ${level} · Checkpoint v1`);
    const version = getVersion.get(program.id, level);
    checkpointCriteria.forEach(([key, label], index) => insertCriterion.run(`criterion-${version.id}-${key}`, version.id, key, label, index + 1));
  }
})();

module.exports = { db };
