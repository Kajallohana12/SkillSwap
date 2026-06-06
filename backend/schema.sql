-- SkillSwap Database Schema
-- Run: mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS skillswap_db;
USE skillswap_db;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  title VARCHAR(100) DEFAULT 'SkillSwap Member',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS skills (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  experience VARCHAR(50),
  exchange VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS skill_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  from_user_id INT NOT NULL,
  to_user_id INT,
  offered_skill VARCHAR(100) NOT NULL,
  requested_skill VARCHAR(100) NOT NULL,
  status ENUM('pending','accepted','rejected') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (from_user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (to_user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Seed demo users (password: password123 for all)
INSERT IGNORE INTO users (name, email, password, title) VALUES
('Alice Smith',    'alice@example.com',  '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Graphic Designer'),
('Bob Johnson',    'bob@example.com',    '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Software Engineer'),
('Carol Williams', 'carol@example.com',  '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Chef & Cook'),
('David Lee',      'david@example.com',  '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Mobile Developer'),
('Emma Davis',     'emma@example.com',   '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Video Editor');

-- Seed demo skills
INSERT IGNORE INTO skills (user_id, name, description, experience, exchange) VALUES
(1, 'Graphic Design',          'Professional graphic design using Adobe tools. I can create logos, banners, social media posts, and complete brand identities.',            '3 Years',  'Python'),
(2, 'Python Programming',      'Expert Python developer with experience in data analysis, automation scripts, web scraping, and backend development with Django/Flask.',   '5 Years',  'Cooking'),
(3, 'Cooking',                 'Experienced cook specializing in Mediterranean and Asian cuisines. I can teach meal prep, spice blending, and healthy cooking techniques.', '4 Years',  'Guitar'),
(4, 'Mobile App Development',  'Flutter and React Native developer. I build cross-platform apps from scratch including UI design, state management, and API integration.',  '2 Years',  'Graphic Design'),
(5, 'Video Editing',           'Professional video editing using Premiere Pro and After Effects. I specialize in short films, YouTube content, and corporate videos.',      '3 Years',  'Photography');
