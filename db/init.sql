-- CanteenCard schema + seed. Loaded by postgres on first start
-- (docker-entrypoint-initdb.d). Runs only when the data volume is empty.

DROP TABLE IF EXISTS transactions, users CASCADE;

CREATE TABLE users (
    id       SERIAL PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role     TEXT NOT NULL,                 -- 'student' | 'cashier' | 'admin'
    balance  NUMERIC(8,2) NOT NULL DEFAULT 0
);

CREATE TABLE transactions (
    id         SERIAL PRIMARY KEY,
    kind       TEXT NOT NULL,               -- 'transfer' | 'topup'
    from_id    INTEGER REFERENCES users(id) ON DELETE CASCADE,
    to_id      INTEGER REFERENCES users(id) ON DELETE CASCADE,
    amount     NUMERIC(8,2) NOT NULL,
    message    TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

-- admin (id 1), cashiers (ids 2..3)
INSERT INTO users (username,password,role,balance) VALUES ('admin','pbkdf2_sha256$260000$fc8623f2d0ca8cb48db3597ba834f46f$f290d5dbe5c40e37c23d5249b71245e1336d9963c10cc8f4d95f0850d21e72a2','admin',0);
INSERT INTO users (username,password,role,balance) VALUES ('cashier.wu','pbkdf2_sha256$260000$f37ce670762811b92e742eec332eb224$565973b7e629c00cdeb7c455d80d78645d6e2846ff699a3e45f83c31113cf7fa','cashier',0);
INSERT INTO users (username,password,role,balance) VALUES ('cashier.diaz','pbkdf2_sha256$260000$771189b4bdb0524f1fb83db9fb85999c$14c2d441f44eec820c09486a1912fbcdad306e1e5792994a9c5c5700bb25a243','cashier',0);

-- students (ids 4..15)
INSERT INTO users (username,password,role,balance) VALUES ('alice','pbkdf2_sha256$260000$8c3216cbab502f81aa42f7e9502d8950$99fd7946960f0b2018e4bdf89fd26ec1e52bb086e3a37c450d12b8c293a9fd2a','student',20.00);
INSERT INTO users (username,password,role,balance) VALUES ('bob','pbkdf2_sha256$260000$e6a77baca8778eaa2160f125d323bcb8$4f13e4fa5d52d875ecb1e6f5f3918073f86e13ca33e63817114c054adbf9e35c','student',12.50);
INSERT INTO users (username,password,role,balance) VALUES ('carol','pbkdf2_sha256$260000$562db87d6015b10883eee8b6ca785d2e$d867834ef550a46d6a4f72059099133c2d86d67c3c51b79cb6fb3bb9b8e71653','student',31.00);
INSERT INTO users (username,password,role,balance) VALUES ('dave','pbkdf2_sha256$260000$0d15cea4ecb6aae9be11ded859f826cb$f2710aef25f2770358e5862fd266179baa9a174c9c4c3c7e1cdf05bf582f9595','student',8.20);
INSERT INTO users (username,password,role,balance) VALUES ('eve','pbkdf2_sha256$260000$bf834271034cf588b3ed3da42f78ee36$0e876104a82bf6a328279424e5681c7b6fa67d220675d592fc110e89f1e231c5','student',45.00);
INSERT INTO users (username,password,role,balance) VALUES ('frank','pbkdf2_sha256$260000$68fa94e7d2cb7d167838088c55308b3f$60a55fb41f7fa65a4a4fe2870123cea1a8055f423b02850cca9eaac5f38743c1','student',3.80);
INSERT INTO users (username,password,role,balance) VALUES ('grace','pbkdf2_sha256$260000$df0dc8ece7799b1b979265a77bd112ee$52a63bf27db135b8e43e92dff116f455284b6cc11d7c2b01e006f121a687a3d8','student',17.40);
INSERT INTO users (username,password,role,balance) VALUES ('heidi','pbkdf2_sha256$260000$5472d27ac29442aa47f61458bb9e7779$cfd4304c166c7ff361c45c809c75abeaded88ec29d9d0d7c424960dbcf291eef','student',22.00);
INSERT INTO users (username,password,role,balance) VALUES ('ivan','pbkdf2_sha256$260000$2af6ff13a0fba1668570137918dd93e5$c961cb12bb78f52d0f1c73bcf7d6d111ea7f7c453cacbbb54328f1be0c476219','student',9.90);
INSERT INTO users (username,password,role,balance) VALUES ('judy','pbkdf2_sha256$260000$957b6c549c9a46dfb27ae23012f8031a$4acfdd6d2636aec0681e26586019c3d0b34536846dd2db8f333c6c031c2c3a12','student',60.00);
INSERT INTO users (username,password,role,balance) VALUES ('mallory','pbkdf2_sha256$260000$ab3b5175ecaed4209c7d108cf909a501$ccb2c250dece7835c20acac963187afb2eb16d0b122a526dec74129823415b52','student',14.30);
INSERT INTO users (username,password,role,balance) VALUES ('niaj','pbkdf2_sha256$260000$68964e8e2a9cd8bc7edf509fbde9a18b$b47f831bc447f76a1f46caa94bb29e32b2f1434dc37be7764501a066c65bfee2','student',27.75);

-- transactions (ids 1..25)
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',5,6,4.50,'Thanks for lunch!',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '1 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,7,20.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '2 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',4,5,3.00,'Coffee',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '3 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,8,15.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '4 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',9,10,6.20,'Pizza share',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '5 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',11,12,2.50,'Bubble tea',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '6 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,13,30.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '7 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',14,15,5.00,'Sorry I was late',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '8 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',6,4,7.50,'Noodles on Tuesday',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '9 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',7,8,1.80,'Vending machine',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '10 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,5,10.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '11 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',10,11,9.00,'Birthday cake, my part',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '12 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',12,13,4.00,'Dumplings',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '13 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,9,5.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '14 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',13,14,12.00,'Group dinner',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '15 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',15,6,3.30,'Sandwich',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '16 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,10,25.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '17 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',8,9,2.00,'You forgot your card again',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '18 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',5,7,6.50,'Hot pot',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '19 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,15,20.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '20 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',11,5,1.50,'Tea',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '21 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',6,10,8.00,'Salad and dessert',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '22 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,12,10.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '23 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',14,13,4.20,'Thanks for yesterday',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '24 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',9,11,3.00,'Breakfast',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '25 days');
