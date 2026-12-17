-- SmartSahay: Child-row translations for benefits, eligibility, documents, steps
-- Run AFTER db/04_translations_remaining.sql
-- Adds Kannada (kn) translations for all 17 schemes' list content.
-- Safe to re-run: uses INSERT ... ON DUPLICATE KEY UPDATE.
USE smartsahay;
SET NAMES utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- New translation tables (run once; IF NOT EXISTS makes reruns safe)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS scheme_benefit_translations (
  benefit_id  INT      NOT NULL,
  lang        CHAR(2)  NOT NULL,
  benefit     TEXT     NOT NULL,
  PRIMARY KEY (benefit_id, lang),
  FOREIGN KEY (benefit_id) REFERENCES scheme_benefits(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS scheme_eligibility_translations (
  eligibility_id INT     NOT NULL,
  lang           CHAR(2) NOT NULL,
  criteria       TEXT    NOT NULL,
  PRIMARY KEY (eligibility_id, lang),
  FOREIGN KEY (eligibility_id) REFERENCES scheme_eligibility(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS scheme_document_translations (
  document_id INT     NOT NULL,
  lang        CHAR(2) NOT NULL,
  document    VARCHAR(255) NOT NULL,
  PRIMARY KEY (document_id, lang),
  FOREIGN KEY (document_id) REFERENCES scheme_documents(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS scheme_step_translations (
  step_id     INT     NOT NULL,
  lang        CHAR(2) NOT NULL,
  instruction TEXT    NOT NULL,
  PRIMARY KEY (step_id, lang),
  FOREIGN KEY (step_id) REFERENCES scheme_steps(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────────────────────
-- Helper: we reference rows by joining on scheme slug + sort_order / step_no
-- ─────────────────────────────────────────────────────────────────────────────

-- =====================================================================
-- 1. PM-KISAN
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'pm-kisan-income-support-scheme'
JOIN (SELECT 1 so, 'ರೈತರಿಗೆ ವರ್ಷಕ್ಕೆ ₹6,000 ನೀಡಲಾಗುತ್ತದೆ.' txt
      UNION ALL SELECT 2, 'ಆಧಾರ್ ಸಂಯೋಜಿತ ಬ್ಯಾಂಕ್ ಖಾತೆಗೆ ನೇರವಾಗಿ ಆನ್‌ಲೈನ್ ಪಾವತಿ ಆಗುತ್ತದೆ; ಮಧ್ಯವರ್ತಿ ಇಲ್ಲ.'
      UNION ALL SELECT 3, 'ಹಣ ಸಾಲವಲ್ಲ — ಕೇಂದ್ರ ಸರ್ಕಾರದ 100% ಹಣಕಾಸು ನೆರವು.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'pm-kisan-income-support-scheme'
JOIN (SELECT 1 so, 'ರಾಜ್ಯ ಅಥವಾ ಕಂದಾಯ ದಾಖಲೆಗಳಲ್ಲಿ ಹೆಸರಿನಲ್ಲಿ ನೋಂದಾಯಿತ ಕೃಷಿ ಭೂಮಿ ಹೊಂದಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಒಂದು ರೈತ ಕುಟುಂಬಕ್ಕೆ (ಪತಿ, ಪತ್ನಿ, ಅಪ್ರಾಪ್ತ ಮಕ್ಕಳು) ಒಂದು ಮಾತ್ರ ಪಾವತಿ.'
      UNION ALL SELECT 3, 'ಭಾರತದಲ್ಲಿ ನೆಲೆಸಿರುವ ಭಾರತೀಯ ನಾಗರಿಕರಾಗಿರಬೇಕು (ಅನಿವಾಸಿ ಭಾರತೀಯರಿಗೆ ಅನ್ವಯಿಸದು).'
      UNION ALL SELECT 4, 'ಮಾನ್ಯ ಆಧಾರ್ ಕಾರ್ಡ್, ಆಧಾರ್ ಸಂಯೋಜಿತ ಬ್ಯಾಂಕ್ ಖಾತೆ ಮತ್ತು ಇ-ಕೆವೈಸಿ ಪೂರ್ಣಗೊಳಿಸಿರಬೇಕು.'
      UNION ALL SELECT 5, '14 ರಾಜ್ಯಗಳಲ್ಲಿ ಹೊಸ ನೋಂದಣಿಗೆ ಕಿಸಾನ್ ಪರಿಚಯ ಪತ್ರ ಕಡ್ಡಾಯ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'pm-kisan-income-support-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land ownership documents (RoR/Pahani)', 'ಭೂ ಮಾಲೀಕತ್ವ ದಾಖಲೆಗಳು (RoR/ಪಹಣಿ)'
      UNION ALL SELECT 'Bank account details (Aadhaar seeded)', 'ಬ್ಯಾಂಕ್ ಖಾತೆ ವಿವರ (ಆಧಾರ್ ಸಂಯೋಜಿತ)') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'pm-kisan-income-support-scheme'
JOIN (SELECT 1 sno, 'ಅಧಿಕೃತ ಪಿಎಂ-ಕಿಸಾನ್ ಪೋರ್ಟಲ್‌ಗೆ ಭೇಟಿ ನೀಡಿ ಅಥವಾ ಮೊಬೈಲ್ ಆಪ್ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ.' txt
      UNION ALL SELECT 2, 'ಹೊಸ ರೈತ ನೋಂದಣಿ ಕ್ಲಿಕ್ ಮಾಡಿ.'
      UNION ALL SELECT 3, 'ವೈಯಕ್ತಿಕ ಮತ್ತು ಭೂ ವಿವರ ನಮೂದಿಸಿ, ದಾಖಲೆಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.'
      UNION ALL SELECT 4, 'ರಾಜ್ಯ ಅಧಿಕಾರಿಗಳ ಪರಿಶೀಲನೆಗಾಗಿ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 2. PMFBY
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'pradhan-mantri-fasal-bima-yojana'
JOIN (SELECT 1 so, 'ಕಡಿಮೆ ಪ್ರೀಮಿಯಂ: ಖಾರಿಫ್ ಬೆಳೆಗೆ 2.0%, ರಬಿ ಬೆಳೆಗೆ 1.5%, ವಾಣಿಜ್ಯ/ತೋಟಗಾರಿಕೆ ಬೆಳೆಗೆ 5.0%.' txt
      UNION ALL SELECT 2, 'ಪ್ರತಿಕೂಲ ಹವಾಮಾನದಿಂದ ಬಿತ್ತನೆ ಮಾಡಲಾಗದ ನಷ್ಟ ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 3, 'ಬರ, ಪ್ರವಾಹ, ಕೀಟ, ರೋಗ, ನೈಸರ್ಗಿಕ ಬೆಂಕಿ ಮತ್ತು ಚಂಡಮಾರುತದಿಂದ ನಿಂತಿರುವ ಬೆಳೆಯ ಹಾನಿ ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 4, 'ಕೊಯ್ಲಿನ ನಂತರ 14 ದಿನಗಳ ವರೆಗೆ ಮತ್ತು ಸ್ಥಳೀಯ ವಿಪತ್ತುಗಳ ನಷ್ಟ ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 5, 'ರಿಮೋಟ್ ಸೆನ್ಸಿಂಗ್, ಡ್ರೋನ್ ಮತ್ತು ನೇರ ಲಾಭ ವರ್ಗಾವಣೆ ಮೂಲಕ ತ್ವರಿತ ಪರಿಹಾರ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'pradhan-mantri-fasal-bima-yojana'
JOIN (SELECT 1 so, 'ಸಾಲ ಮಾಡಿದ ಮತ್ತು ಮಾಡದ ಎಲ್ಲ ರೈತರಿಗೆ ಮುಕ್ತ.' txt
      UNION ALL SELECT 2, 'ಅಧಿಸೂಚಿತ ಬೆಳೆ ಬೆಳೆಯುವ ಮಾಲೀಕ-ಕೃಷಿಕ ಮತ್ತು ಪಾಲು ರೈತರನ್ನು ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 3, 'ನೋಂದಣಿ 100% ಸ್ವಯಂಪ್ರೇರಿತ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'pradhan-mantri-fasal-bima-yojana'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Bank passbook', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್'
      UNION ALL SELECT 'Land records (RTC/Pahani)', 'ಭೂ ದಾಖಲೆಗಳು (RTC/ಪಹಣಿ)'
      UNION ALL SELECT 'Crop sowing certificate', 'ಬೆಳೆ ಬಿತ್ತನೆ ಪ್ರಮಾಣಪತ್ರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'pradhan-mantri-fasal-bima-yojana'
JOIN (SELECT 1 sno, 'ಅಧಿಕೃತ PMFBY ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ನೋಂದಾಯಿಸಿ ಅಥವಾ ಹತ್ತಿರದ ಬ್ಯಾಂಕ್/CSC ಸಂಪರ್ಕಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಭೂಮಿ ಮತ್ತು ಬೆಳೆ ಬಿತ್ತನೆ ವಿವರ ನಮೂದಿಸಿ.'
      UNION ALL SELECT 3, 'ಸಬ್ಸಿಡಿ ಪ್ರೀಮಿಯಂ ಮೊತ್ತ ಪಾವತಿಸಿ.'
      UNION ALL SELECT 4, 'ವಿಮಾ ಪಾಲಿಸಿ ರಸೀದಿ ಸಂಗ್ರಹಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 3. Kisan Credit Card
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'kisan-credit-card-scheme'
JOIN (SELECT 1 so, 'ಸಮಯಕ್ಕೆ ತಿರುಗಿ ಪಾವತಿಸಿದವರಿಗೆ ವಾರ್ಷಿಕ 4% ಬಡ್ಡಿ (ಮೂಲ 7%, 3% ಪ್ರೋತ್ಸಾಹ ಬಡ್ಡಿ ರಿಯಾಯಿತಿ).' txt
      UNION ALL SELECT 2, '₹1.60 ಲಕ್ಷದವರೆಗೆ ಅಡಮಾನ ರಹಿತ ಸಾಲ.'
      UNION ALL SELECT 3, 'ಸಣ್ಣ ರೈತರಿಗೆ ₹10,000 ರಿಂದ ₹50,000 ಫ್ಲೆಕ್ಸಿ ಮಿತಿ.'
      UNION ALL SELECT 4, 'ಬೆಳೆ ಬೇಸಾಯ, ಕೊಯ್ಲೋತ್ತರ, ಮನೆ ಬಳಕೆ ಮತ್ತು ಆಸ್ತಿ ನಿರ್ವಹಣೆ ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 5, 'ATM ಸೌಲಭ್ಯದ RuPay ಡೆಬಿಟ್ ಕಾರ್ಡ್ ನೀಡಲಾಗುತ್ತದೆ.'
      UNION ALL SELECT 6, 'ಅಂತರ್ನಿರ್ಮಿತ ಬೆಳೆ ವಿಮೆ ಮತ್ತು ಐಚ್ಛಿಕ ವೈಯಕ್ತಿಕ ಅಪಘಾತ ವಿಮೆ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'kisan-credit-card-scheme'
JOIN (SELECT 1 so, 'ವೈಯಕ್ತಿಕ ಅಥವಾ ಜಂಟಿ ಮಾಲೀಕ-ಕೃಷಿಕರು.' txt
      UNION ALL SELECT 2, 'ಬಾಡಿಗೆ ರೈತರು, ಪಾಲು ರೈತರು ಮತ್ತು ಮೌಖಿಕ ಗೇಣಿದಾರರು.'
      UNION ALL SELECT 3, 'ಸ್ವಸಹಾಯ ಗುಂಪುಗಳು (SHG) ಮತ್ತು ಜಂಟಿ ಹೊಣೆ ಗುಂಪುಗಳು (JLG).'
      UNION ALL SELECT 4, 'ಪಶುಸಂಗೋಪನೆ, ಹೈನುಗಾರಿಕೆ, ಮೀನುಗಾರಿಕೆ ರೈತರು.'
      UNION ALL SELECT 5, 'ವಯಸ್ಸು 18 ರಿಂದ 75 ವರ್ಷ (ಹಿರಿಯ ನಾಗರಿಕರಿಗೆ ಸಹ-ಸಾಲಗಾರ ಅಗತ್ಯ).') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'kisan-credit-card-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'PAN Card or Voter ID', 'ಪ್ಯಾನ್ ಕಾರ್ಡ್ ಅಥವಾ ಮತದಾರ ಗುರುತಿನ ಚೀಟಿ'
      UNION ALL SELECT 'Land documents', 'ಭೂ ದಾಖಲೆಗಳು'
      UNION ALL SELECT 'Passport size photographs', 'ಪಾಸ್‌ಪೋರ್ಟ್ ಗಾತ್ರದ ಫೋಟೋಗಳು') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'kisan-credit-card-scheme'
JOIN (SELECT 1 sno, 'PM-ಕಿಸಾನ್ ಪೋರ್ಟಲ್‌ನಿಂದ KCC ಅರ್ಜಿ ನಮೂನೆ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ.' txt
      UNION ALL SELECT 2, 'ನಮೂನೆ ತುಂಬಿ ಅಗತ್ಯ KYC ಮತ್ತು ಭೂ ದಾಖಲೆ ಲಗತ್ತಿಸಿ.'
      UNION ALL SELECT 3, 'ಹತ್ತಿರದ ಬ್ಯಾಂಕ್ ಶಾಖೆಗೆ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 4, 'ಕ್ಷೇತ್ರ ಪರಿಶೀಲನೆಯ ನಂತರ ಬ್ಯಾಂಕ್ ಕಾರ್ಡ್ ನೀಡಿ ಮಿತಿ ನಿರ್ಧರಿಸುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 4. PMKSY
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'pm-krishi-sinchai-yojana'
JOIN (SELECT 1 so, 'ಸಣ್ಣ ಮತ್ತು ಅತಿ ಸಣ್ಣ ರೈತರಿಗೆ ಸೂಕ್ಷ್ಮ ನೀರಾವರಿ ಅಳವಡಿಕೆಗೆ 55% ವರೆಗೆ ಸಹಾಯಧನ.' txt
      UNION ALL SELECT 2, 'ಇತರ ರೈತರಿಗೆ 45% ವರೆಗೆ ಸಹಾಯಧನ.'
      UNION ALL SELECT 3, 'ನೇರ ಲಾಭ ವರ್ಗಾವಣೆ (DBT) ಮೂಲಕ ಸಹಾಯಧನ ಜಮಾ.'
      UNION ALL SELECT 4, 'ನೀರು ಸಂಗ್ರಹಣೆ ಮತ್ತು ವಿತರಣೆಗೆ ನೆರವು.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'pm-krishi-sinchai-yojana'
JOIN (SELECT 1 so, 'ಭಾರತ ನಾಗರಿಕರಾಗಿರಬೇಕು; ವಯಸ್ಸು ಕನಿಷ್ಠ 18 ವರ್ಷ.' txt
      UNION ALL SELECT 2, 'ಹೆಸರಿನಲ್ಲಿ ಮಾನ್ಯ ಕೃಷಿ ಭೂ ದಾಖಲೆ ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 3, 'SHG, ಸಹಕಾರ ಸಂಘ ಸದಸ್ಯರು ಮತ್ತು ಕನಿಷ್ಠ 7 ವರ್ಷ ಗೇಣಿ ಒಪ್ಪಂದ ಹೊಂದಿರುವ ಬಾಡಿಗೆ ರೈತರು ಅರ್ಹರು.'
      UNION ALL SELECT 4, 'ಒಬ್ಬ ಫಲಾನುಭವಿಗೆ ಗರಿಷ್ಠ 5 ಹೆಕ್ಟೇರ್ ಮಿತಿ.'
      UNION ALL SELECT 5, 'ಒಂದು ಕೃಷಿ ಕುಟುಂಬದ ಒಬ್ಬ ಸದಸ್ಯರು ಮಾತ್ರ ಮೂಲ ಸಲಕರಣೆ ಸಹಾಯಧನ ಪಡೆಯಬಹುದು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'pm-krishi-sinchai-yojana'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land ownership documents', 'ಭೂ ಮಾಲೀಕತ್ವ ದಾಖಲೆಗಳು'
      UNION ALL SELECT 'Bank passbook details', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್ ವಿವರ'
      UNION ALL SELECT 'Quotation for the micro-irrigation system from an empanelled vendor', 'ಅನುಮೋದಿತ ಮಾರಾಟಗಾರರಿಂದ ಸೂಕ್ಷ್ಮ ನೀರಾವರಿ ವ್ಯವಸ್ಥೆಯ ದರಪಟ್ಟಿ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'pm-krishi-sinchai-yojana'
JOIN (SELECT 1 sno, 'ರಾಜ್ಯ ಕೃಷಿ ಅಥವಾ ತೋಟಗಾರಿಕೆ ಇಲಾಖೆ ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಅಗತ್ಯ ದಾಖಲೆ ಮತ್ತು ದರಪಟ್ಟಿ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ಅಧಿಕಾರಿಗಳು ಕ್ಷೇತ್ರ ಪರಿಶೀಲನೆ ನಡೆಸುತ್ತಾರೆ.'
      UNION ALL SELECT 4, 'ವ್ಯವಸ್ಥೆ ಅಳವಡಿಸಿ, DBT ಸಹಾಯಧನ ಸ್ವೀಕರಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 5. Soil Health Card
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'soil-health-card-scheme'
JOIN (SELECT 1 so, 'ಅನಗತ್ಯ ರಾಸಾಯನಿಕ ಬಳಕೆ ತಡೆಯಲು ವೈಯಕ್ತಿಕ ಗೊಬ್ಬರ ಶಿಫಾರಸು.' txt
      UNION ALL SELECT 2, 'ಆರು ವಿವಿಧ ಬೆಳೆಗಳಿಗೆ ಅನುಗುಣವಾದ ಪ್ರಮಾಣದ ಶಿಫಾರಸು.'
      UNION ALL SELECT 3, 'ಅನಗತ್ಯ ಗೊಬ್ಬರ ಖರೀದಿ ತಪ್ಪಿಸಿ ಒಟ್ಟಾರೆ ಬೇಸಾಯ ವೆಚ್ಚ ಕಡಿಮೆಯಾಗುತ್ತದೆ.'
      UNION ALL SELECT 4, 'ಆಮ್ಲೀಯ ಅಥವಾ ಕ್ಷಾರೀಯ ಮಣ್ಣಿಗೆ ಸರಿಪಡಿಸುವ ಕ್ರಮಗಳ ಸಲಹೆ.'
      UNION ALL SELECT 5, 'ಬೆಳೆ ಇಳುವರಿ ಹೆಚ್ಚಿಸಿ ದೀರ್ಘಕಾಲೀನ ಭೂ ಆರೋಗ್ಯ ಕಾಪಾಡುತ್ತದೆ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'soil-health-card-scheme'
JOIN (SELECT 1 so, 'ಭಾರತದ ಎಲ್ಲ ರೈತರು ಅರ್ಹರು.' txt
      UNION ALL SELECT 2, 'ಭೂ ಹಿಡುವಳಿ ಗಾತ್ರ ಮಿತಿ ಇಲ್ಲ.'
      UNION ALL SELECT 3, 'ನೀರಾವರಿ ಮತ್ತು ಮಳೆಯಾಧಾರಿತ ಎಲ್ಲ ಕೃಷಿ ಭೂಮಿ ಒಳಗೊಳ್ಳುತ್ತದೆ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'soil-health-card-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land details/Survey number', 'ಭೂಮಿ ವಿವರ / ಸರ್ವೆ ಸಂಖ್ಯೆ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'soil-health-card-scheme'
JOIN (SELECT 1 sno, 'ಕೃಷಿ ಇಲಾಖೆ ಅಧಿಕಾರಿಗಳು ಗ್ರಾಮ ಗುಂಪುಗಳಿಂದ ಮಣ್ಣಿನ ಮಾದರಿ ಸಂಗ್ರಹಿಸುತ್ತಾರೆ.' txt
      UNION ALL SELECT 2, 'ಮಾದರಿಗಳನ್ನು ಮಣ್ಣು ಪರೀಕ್ಷಾ ಪ್ರಯೋಗಾಲಯಕ್ಕೆ ಕಳುಹಿಸಲಾಗುತ್ತದೆ.'
      UNION ALL SELECT 3, 'ಮಣ್ಣು ಆರೋಗ್ಯ ಕಾರ್ಡ್ ಮುದ್ರಿಸಿ ರೈತರಿಗೆ ವಿತರಿಸಲಾಗುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 6. NMSA
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'national-mission-on-sustainable-agriculture'
JOIN (SELECT 1 so, 'ಸಮಗ್ರ ಕೃಷಿ ವ್ಯವಸ್ಥೆ (IFS) ಸಹಾಯಧನ ಕುಟುಂಬಕ್ಕೆ ₹30,000 ವರೆಗೆ.' txt
      UNION ALL SELECT 2, 'ಸಾಮಾನ್ಯ ಕೃಷಿ ಸೌಲಭ್ಯ (ಮೇವು/ಧಾನ್ಯ ಬ್ಯಾಂಕ್) ನಿರ್ಮಾಣಕ್ಕೆ ಬಂಡವಾಳ ಸಹಾಯಧನ.'
      UNION ALL SELECT 3, 'ಮೀನುಗಾರಿಕೆ, ಹೈನುಗಾರಿಕೆ, ಜೇನು ಸಾಕಣೆ ಮುಂತಾದ ಪೂರಕ ಆದಾಯ ಮೂಲ ಸ್ಥಾಪನೆಗೆ ನೆರವು.'
      UNION ALL SELECT 4, '"ಪ್ರತಿ ಹನಿಗೆ ಹೆಚ್ಚು ಬೆಳೆ" ಅಡಿ ಸೂಕ್ಷ್ಮ ನೀರಾವರಿ ತಾಂತ್ರಿಕ ಸ್ಥಾಪನೆ ನೆರವು.'
      UNION ALL SELECT 5, 'ಕಟ್ಟಿಗೆ/ಹಣ್ಣಿನ ಆದಾಯ ಹೆಚ್ಚಿಸಲು ಕೃಷಿ ಅರಣ್ಯ ವೃಕ್ಷ ನೆಡುವಿಕೆ ಸಹಾಯಧನ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'national-mission-on-sustainable-agriculture'
JOIN (SELECT 1 so, 'ಎಲ್ಲ ರೈತರು ಅರ್ಹರು; ಮಹಿಳೆ, SC ಮತ್ತು ST ರೈತರಿಗೆ ಆದ್ಯತೆ.' txt
      UNION ALL SELECT 2, 'ಶುಷ್ಕ, ಅರೆ-ಶುಷ್ಕ ಮತ್ತು ಉಪ-ಆರ್ದ್ರ ಪ್ರದೇಶಗಳಿಗೆ ಆದ್ಯತೆ (60%ಕ್ಕಿಂತ ಕಡಿಮೆ ನೀರಾವರಿ ಭೂಮಿ).'
      UNION ALL SELECT 3, 'ಮಾನ್ಯ ಭೂ ದಾಖಲೆ ಮತ್ತು ಆಧಾರ್ ಕಾರ್ಡ್ ಇರಬೇಕು.'
      UNION ALL SELECT 4, 'ಸಾಮಾನ್ಯವಾಗಿ ಮಾನ್ಯ ಮಣ್ಣು ಆರೋಗ್ಯ ಕಾರ್ಡ್ ಅಗತ್ಯ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'national-mission-on-sustainable-agriculture'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land ownership proof', 'ಭೂ ಮಾಲೀಕತ್ವ ಪುರಾವೆ'
      UNION ALL SELECT 'Soil Health Card', 'ಮಣ್ಣು ಆರೋಗ್ಯ ಕಾರ್ಡ್'
      UNION ALL SELECT 'Bank account details', 'ಬ್ಯಾಂಕ್ ಖಾತೆ ವಿವರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'national-mission-on-sustainable-agriculture'
JOIN (SELECT 1 sno, 'ಜಿಲ್ಲಾ ಕೃಷಿ ಕಚೇರಿಗೆ ಸಂಪರ್ಕಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಸಮಗ್ರ ಕೃಷಿ ಅಥವಾ ಕೃಷಿ ಅರಣ್ಯ ಅಳವಡಿಕೆಗೆ ಪ್ರಸ್ತಾವನೆ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ಅನುಮೋದನೆ ಮತ್ತು ನಿಧಿ ನಿರ್ವಹಣೆ ಜಿಲ್ಲೆ/ರಾಜ್ಯ ಮಟ್ಟದಲ್ಲಿ ಗುಂಪು ಆಧಾರದಲ್ಲಿ ನಡೆಯುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 7. Agriculture Mechanization Subsidy
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'agriculture-mechanization-subsidy'
JOIN (SELECT 1 so, 'ಸಾಮಾನ್ಯ ರೈತರಿಗೆ ಟ್ರ್ಯಾಕ್ಟರ್, ಟಿಲ್ಲರ್ ಮುಂತಾದ ಯಂತ್ರಗಳ ಮೇಲೆ 40%–50% ಸಹಾಯಧನ.' txt
      UNION ALL SELECT 2, 'ಮಹಿಳೆ, SC, ST ಮತ್ತು ಸಣ್ಣ/ಅತಿ ಸಣ್ಣ ರೈತರಿಗೆ 50%–80% ಸಹಾಯಧನ.'
      UNION ALL SELECT 3, 'ಕಸ್ಟಮ್ ಹೈರಿಂಗ್ ಸೆಂಟರ್ (CHC) ಸ್ಥಾಪನೆಗೆ ಗುಂಪುಗಳಿಗೆ 40%–100% ಅನುದಾನ.'
      UNION ALL SELECT 4, 'ಸಹಾಯಧನ ಮೊತ್ತ ನೇರ ಲಾಭ ವರ್ಗಾವಣೆ (DBT) ಮೂಲಕ.'
      UNION ALL SELECT 5, 'ಸೌರ ಸಿಂಪಡಕ ಮತ್ತು ಕೃಷಿ ಡ್ರೋನ್‌ಗಳಂತಹ ವಿಶೇಷ ಸಲಕರಣೆಗಳಿಗೆ ಬೆಂಬಲ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'agriculture-mechanization-subsidy'
JOIN (SELECT 1 so, 'ಮಾನ್ಯ ದಾಖಲೆಗಳೊಂದಿಗೆ ಕೃಷಿ ಭೂಮಿ ಮಾಲೀಕರಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಸಣ್ಣ, ಅತಿ ಸಣ್ಣ, ಮಹಿಳೆ, SC ಮತ್ತು ST ರೈತರಿಗೆ ಆದ್ಯತೆ.'
      UNION ALL SELECT 3, 'ಒಂದೇ ವರ್ಗದ ಯಂತ್ರಕ್ಕೆ ಮತ್ತೆ ಸಹಾಯಧನ ಪಡೆಯಲು 7–10 ವರ್ಷ ನಿರೀಕ್ಷಣಾ ಅವಧಿ ಅನ್ವಯ.'
      UNION ALL SELECT 4, 'SHG, ಸಹಕಾರ ಸಂಘ ಮತ್ತು FPO ಗಳು CHC ಅನುದಾನಕ್ಕೆ ಅರ್ಹ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'agriculture-mechanization-subsidy'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land records (7/12 extract or RoR)', 'ಭೂ ದಾಖಲೆಗಳು (7/12 ಉದ್ಧರಣ ಅಥವಾ RoR)'
      UNION ALL SELECT 'Bank passbook', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್'
      UNION ALL SELECT 'Quotation of the machinery from a certified dealer', 'ಪ್ರಮಾಣಿತ ಮಾರಾಟಗಾರರಿಂದ ಯಂತ್ರದ ದರಪಟ್ಟಿ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'agriculture-mechanization-subsidy'
JOIN (SELECT 1 sno, 'ಕೃಷಿ ಯಾಂತ್ರೀಕರಣ DBT ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ನೋಂದಾಯಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಅಗತ್ಯ ಯಂತ್ರ ಮತ್ತು ಪರಿಶೀಲಿತ ತಯಾರಕ/ಮಾರಾಟಗಾರ ಆಯ್ಕೆ ಮಾಡಿ.'
      UNION ALL SELECT 3, 'ದಾಖಲೆಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 4, 'ಅನುಮೋದನೆ ನಂತರ ಸಲಕರಣೆ ಖರೀದಿಸಿ, DBT ಮೂಲಕ ಸಹಾಯಧನ ಸ್ವೀಕರಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 8. PM-KUSUM
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'pm-kusum-scheme'
JOIN (SELECT 1 so, '25 ವರ್ಷ ಗ್ರಿಡ್‌ಗೆ ಹೆಚ್ಚುವರಿ ಸೌರ ವಿದ್ಯುತ್ ಮಾರಿ ನಿಯಮಿತ ಆದಾಯ.' txt
      UNION ALL SELECT 2, 'ಸೌರ ಡೆವಲಪರ್‌ಗಳಿಗೆ ಬರಡು ಭೂಮಿ ಬಾಡಿಗೆಗೆ ನೀಡಿ ವಾರ್ಷಿಕ ಆದಾಯ.'
      UNION ALL SELECT 3, 'ಸೌರ ಪಂಪ್‌ಗಳ ಮೇಲೆ ಸರ್ಕಾರದಿಂದ 60% ಸಹಾಯಧನ (7.5 HP ವರೆಗೆ).'
      UNION ALL SELECT 4, 'ಹಗಲು ನೀರಾವರಿ ಖಚಿತ; ಗ್ರಿಡ್ ಮೇಲೆ ಅವಲಂಬನೆ ಕಡಿಮೆ.'
      UNION ALL SELECT 5, 'ಇಂಧನ ವೆಚ್ಚ ಶೂನ್ಯ; ಇಂಗಾಲ ಹೊರಸೂಸುವಿಕೆ ಕಡಿಮೆ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'pm-kusum-scheme'
JOIN (SELECT 1 so, 'ವೈಯಕ್ತಿಕ ರೈತರು, FPO, ಸಹಕಾರ ಸಂಘ, ಪಂಚಾಯತ್ ಮತ್ತು ನೀರು ಬಳಕೆದಾರ ಸಂಘ ಅರ್ಹ.' txt
      UNION ALL SELECT 2, 'ಸೌರ ಸ್ಥಾವರಕ್ಕೆ ಬರಡು, ಪಾಳು, ಕೃಷಿ, ಮೇಯಿಸುವ ಅಥವಾ ಜೌಗು ಭೂಮಿ ಬಳಸಬಹುದು.'
      UNION ALL SELECT 3, 'ಸೌರ ಪಂಪ್‌ಗೆ ಮಾನ್ಯ ನೀರಿನ ಮೂಲ/ಕೊರೆಯುವ ಅನುಮತಿ ಸಹಿತ ಕೃಷಿ ಭೂಮಿ ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 4, 'ಪಂಪ್‌ಗಳಿಗೆ ಸಹಾಯಧನ 7.5 HP ಸಾಮರ್ಥ್ಯಕ್ಕೆ ಮಿತಿ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'pm-kusum-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land ownership documents', 'ಭೂ ಮಾಲೀಕತ್ವ ದಾಖಲೆಗಳು'
      UNION ALL SELECT 'Proof of water source permission', 'ನೀರಿನ ಮೂಲ ಅನುಮತಿ ಪ್ರಮಾಣಪತ್ರ'
      UNION ALL SELECT 'Bank account details', 'ಬ್ಯಾಂಕ್ ಖಾತೆ ವಿವರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'pm-kusum-scheme'
JOIN (SELECT 1 sno, 'ರಾಜ್ಯ ನವೀಕರಿಸಬಹುದಾದ ಇಂಧನ ಪೋರ್ಟಲ್‌ಗೆ ಭೇಟಿ ನೀಡಿ.' txt
      UNION ALL SELECT 2, 'ಸೂಕ್ತ PM-KUSUM ಘಟಕ (ಸೌರ ಪಂಪ್ ಅಥವಾ ವಿದ್ಯುತ್ ಸ್ಥಾವರ) ಆಯ್ಕೆ ಮಾಡಿ.'
      UNION ALL SELECT 3, 'ಭೂಮಿ ಮತ್ತು KYC ವಿವರ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 4, 'ಫಲಾನುಭವಿ ಪಾಲು ಪಾವತಿಸಿ; ಅನುಮೋದಿತ ಮಾರಾಟಗಾರರಿಂದ ಅಳವಡಿಕೆ ನಡೆಯುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 9. Krishi Bhagya
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'krishi-bhagya-scheme'
JOIN (SELECT 1 so, 'ಕೃಷಿ ಹೊಂಡ ತೋಡಲು ಸಾಮಾನ್ಯ ವರ್ಗಕ್ಕೆ 80%, SC/ST ಗೆ 90% ಸಹಾಯಧನ.' txt
      UNION ALL SELECT 2, 'ಆವಿಯಾಗುವಿಕೆ ತಡೆಯಲು ಹೊಂಡ ಲೈನಿಂಗ್ ಮತ್ತು ಮುಚ್ಚಳಕ್ಕೆ 80%–90% ಸಹಾಯಧನ.'
      UNION ALL SELECT 3, 'ನೀರೆತ್ತುವ ಪಂಪ್‌ಗಳ ಮೇಲೆ 50% ಸಹಾಯಧನ.'
      UNION ALL SELECT 4, 'ಡ್ರಿಪ್ ಅಥವಾ ಸ್ಪ್ರಿಂಕ್ಲರ್ ನೀರಾವರಿ ಘಟಕಕ್ಕೆ ಆರ್ಥಿಕ ನೆರವು.'
      UNION ALL SELECT 5, 'ಪಾಲಿಹೌಸ್/ಷೇಡ್‌ನೆಟ್ ಹೌಸ್ ನಿರ್ಮಾಣಕ್ಕೆ 50% ಸಹಾಯಧನ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'krishi-bhagya-scheme'
JOIN (SELECT 1 so, 'ಕರ್ನಾಟಕದ ಶಾಶ್ವತ ನಿವಾಸಿ ರೈತರಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಭೂಮಿ ಮಳೆಯಾಧಾರಿತ (ಒಣಭೂಮಿ) ಅಥವಾ ಬರ-ಪೀಡಿತ ಪ್ರದೇಶದಲ್ಲಿರಬೇಕು.'
      UNION ALL SELECT 3, '1 ಎಕರೆಯಿಂದ 5 ಹೆಕ್ಟೇರ್ ಭೂಮಿ ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 4, 'ಕರ್ನಾಟಕ FRUITS ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ಮಾನ್ಯ FID ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 5, 'ಕಳೆದ 5 ವರ್ಷಗಳಲ್ಲಿ ಈ ಯೋಜನೆ ಅಡಿ ಸ್ವೀಕರಿಸಿರಬಾರದು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'krishi-bhagya-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'FRUITS ID', 'FRUITS ಗುರುತಿನ ಸಂಖ್ಯೆ'
      UNION ALL SELECT 'Land records (RTC)', 'ಭೂ ದಾಖಲೆಗಳು (RTC)'
      UNION ALL SELECT 'Bank passbook', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'krishi-bhagya-scheme'
JOIN (SELECT 1 sno, 'FRUITS ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ನೋಂದಣಿ ಖಚಿತಪಡಿಸಿ.' txt
      UNION ALL SELECT 2, 'ರೈತ ಮಿತ್ರ ಪೋರ್ಟಲ್ ಮೂಲಕ ಅಥವಾ RSK ನಲ್ಲಿ ಆಫ್‌ಲೈನ್ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ಅಗತ್ಯ ದರಪಟ್ಟಿ ಮತ್ತು ಭೂ ವಿವರ ಲಗತ್ತಿಸಿ.'
      UNION ALL SELECT 4, 'ಕ್ಷೇತ್ರ ತಪಾಸಣೆ ಮತ್ತು ಬಜೆಟ್ ಹಂಚಿಕೆಗೆ ಅನುಸಾರ ಅನುಮೋದನೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 10. Raitha Vidya Nidhi
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'raitha-vidya-nidhi-scholarship'
JOIN (SELECT 1 so, 'ವರ್ಷಕ್ಕೆ ₹2,000 ರಿಂದ ₹11,000 ಆರ್ಥಿಕ ನೆರವು.' txt
      UNION ALL SELECT 2, 'ಹಣ ನೇರವಾಗಿ DBT ಮೂಲಕ ವಿದ್ಯಾರ್ಥಿಯ ಬ್ಯಾಂಕ್ ಖಾತೆಗೆ ಜಮಾ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'raitha-vidya-nidhi-scholarship'
JOIN (SELECT 1 so, 'ಕರ್ನಾಟಕದಲ್ಲಿ ನೋಂದಾಯಿತ ರೈತ ಅಥವಾ ಕೃಷಿ ಕಾರ್ಮಿಕರ ಮಗ/ಮಗಳಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಪೋಷಕರಿಗೆ ಮಾನ್ಯ FRUITS ID ಇರಬೇಕು.'
      UNION ALL SELECT 3, 'ಕುಟುಂಬದ ಕೃಷಿ ಭೂ ಹಿಡುವಳಿ 5 ಹೆಕ್ಟೇರ್ ಒಳಗಿರಬೇಕು.'
      UNION ALL SELECT 4, 'ಕುಟುಂಬದ ವಾರ್ಷಿಕ ಆದಾಯ ₹8 ಲಕ್ಷ ಮೀರಬಾರದು.'
      UNION ALL SELECT 5, 'ವಿದ್ಯಾರ್ಥಿ ಕರ್ನಾಟಕದ ಮಾನ್ಯ ಸಂಸ್ಥೆಯಲ್ಲಿ ನೋಂದಾಯಿತ ಮತ್ತು ಹಿಂದಿನ ವರ್ಷ ತೇರ್ಗಡೆಯಾಗಿರಬೇಕು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'raitha-vidya-nidhi-scholarship'
JOIN (SELECT 'Aadhaar Card (Student and Parent)' en, 'ಆಧಾರ್ ಕಾರ್ಡ್ (ವಿದ್ಯಾರ್ಥಿ ಮತ್ತು ಪೋಷಕರು)' txt
      UNION ALL SELECT 'Parent''s FRUITS ID', 'ಪೋಷಕರ FRUITS ID'
      UNION ALL SELECT 'Income Certificate', 'ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ'
      UNION ALL SELECT 'Previous year marks card', 'ಹಿಂದಿನ ವರ್ಷದ ಅಂಕಪಟ್ಟಿ'
      UNION ALL SELECT 'Aadhaar-seeded bank account details', 'ಆಧಾರ್ ಸಂಯೋಜಿತ ಬ್ಯಾಂಕ್ ಖಾತೆ ವಿವರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'raitha-vidya-nidhi-scholarship'
JOIN (SELECT 1 sno, 'ರಾಜ್ಯ ವಿದ್ಯಾರ್ಥಿವೇತನ ಪೋರ್ಟಲ್ (SSP) ಭೇಟಿ ನೀಡಿ.' txt
      UNION ALL SELECT 2, 'ಖಾತೆ ತೆರೆಯಿರಿ ಅಥವಾ ಲಾಗಿನ್ ಮಾಡಿ.'
      UNION ALL SELECT 3, 'ವಿದ್ಯಾರ್ಥಿಯ ವಿವರ ಮತ್ತು ಪೋಷಕರ FRUITS ID ನಮೂದಿಸಿ.'
      UNION ALL SELECT 4, 'ದಾಖಲೆಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 11. Siri Dhanya Promotion
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'siri-dhanya-promotion'
JOIN (SELECT 1 so, 'ರೈತರಿಗೆ ಹೆಕ್ಟೇರ್‌ಗೆ ₹10,000 ನೇರ ಪ್ರೋತ್ಸಾಹ (ರೈತ ಸಿರಿ ಯೋಜನೆ).' txt
      UNION ALL SELECT 2, '50% ಬೀಜ ಸಹಾಯಧನ, ತರಬೇತಿ ಕಾರ್ಯಾಗಾರ ಮತ್ತು ಸಂಸ್ಕರಣಾ ಯಂತ್ರ ಅನುದಾನ.'
      UNION ALL SELECT 3, 'GPS ಪರಿಶೀಲನೆ ನಂತರ DBT ಮೂಲಕ ಎರಡು ಕಂತುಗಳಲ್ಲಿ ಹಣ ಜಮಾ.'
      UNION ALL SELECT 4, 'ಮಧುಮೇಹ, ಜೀರ್ಣಕ್ರಿಯೆ ಮತ್ತು ಗ್ಲೂಟನ್ ಅಲರ್ಜಿ ನಿರ್ವಹಣೆಗೆ ಸಹಾಯ ಮಾಡುವ ಧಾನ್ಯಗಳ ಪ್ರೋತ್ಸಾಹ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'siri-dhanya-promotion'
JOIN (SELECT 1 so, '5 ಮೂಲ ಸಿರಿಧಾನ್ಯಗಳಲ್ಲಿ (ನವಣೆ, ಊದಲು, ಹಾರಕ, ಸಾಮೆ, ಬರಗು) ಯಾವುದಾದರೂ ಬೆಳೆಯುವ ನೋಂದಾಯಿತ ಭೂ ಮಾಲೀಕ ರೈತರಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ನಗದು ಲಾಭ ಒಬ್ಬ ಫಲಾನುಭವಿಗೆ ಗರಿಷ್ಠ 2 ಹೆಕ್ಟೇರ್‌ಗೆ ಮಿತಿ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'siri-dhanya-promotion'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'FRUITS ID', 'FRUITS ಗುರುತಿನ ಸಂಖ್ಯೆ'
      UNION ALL SELECT 'Land records (RTC)', 'ಭೂ ದಾಖಲೆಗಳು (RTC)'
      UNION ALL SELECT 'Bank passbook', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'siri-dhanya-promotion'
JOIN (SELECT 1 sno, 'FRUITS ಪೋರ್ಟಲ್ ನೋಂದಣಿ ಖಚಿತಪಡಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಸಿರಿಧಾನ್ಯ ಪ್ರೋತ್ಸಾಹ ಯೋಜನೆಗೆ ರೈತ ಮಿತ್ರ ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ಬಿತ್ತನೆಯಾದ 30 ದಿನಗಳ ನಂತರ ಅಧಿಕಾರಿಗಳು GPS ಆಧಾರಿತ ಬೆಳೆ ಫೋಟೋ ಪರಿಶೀಲನೆ ನಡೆಸುತ್ತಾರೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 12. Zero-Percent Interest Agricultural Credit
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'zero-percent-interest-agricultural-credit'
JOIN (SELECT 1 so, '₹3.00 ಲಕ್ಷ ವರೆಗೆ (ಕೆಲವು PACS ನಲ್ಲಿ ₹5.00 ಲಕ್ಷ) ಅಲ್ಪಾವಧಿ ಬೆಳೆ ಸಾಲದ ಮೇಲೆ 0% ಬಡ್ಡಿ.' txt
      UNION ALL SELECT 2, 'ಪಶುಸಂಗೋಪನೆ ಮತ್ತು ಮೀನುಗಾರಿಕೆಗೆ ₹2.00 ಲಕ್ಷ ವರ್ಕಿಂಗ್ ಕ್ಯಾಪಿಟಲ್ ಮೇಲೆ 0% ಬಡ್ಡಿ.'
      UNION ALL SELECT 3, 'ಮಧ್ಯ ಮತ್ತು ದೀರ್ಘಾವಧಿ ₹10–15 ಲಕ್ಷ ಸಾಲದ ಮೇಲೆ ಕೇವಲ 3% ಬಡ್ಡಿ.'
      UNION ALL SELECT 4, 'ರಾಜ್ಯ ಸರ್ಕಾರ ಸಹಕಾರ ಬ್ಯಾಂಕ್‌ಗೆ ಸಂಪೂರ್ಣ ಬಡ್ಡಿ ಭಾರ ಪಾವತಿಸುತ್ತದೆ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'zero-percent-interest-agricultural-credit'
JOIN (SELECT 1 so, 'ಕರ್ನಾಟಕದ ಶಾಶ್ವತ ನಿವಾಸಿ ನಾಗರಿಕರಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಮಾನ್ಯ ಕೃಷಿ ಭೂಮಿ ಹೊಂದಿರುವ ಸಣ್ಣ ಅಥವಾ ಅತಿ ಸಣ್ಣ ರೈತರಾಗಿರಬೇಕು.'
      UNION ALL SELECT 3, 'ಸಾಲ ಕಟ್ಟುನಿಟ್ಟಾಗಿ ಕೃಷಿ ಉತ್ಪಾದನೆ ಅಥವಾ ಸಂಬಂಧಿತ ಚಟುವಟಿಕೆಗಳಿಗೆ ಮಾತ್ರ.'
      UNION ALL SELECT 4, 'ಅಧಿಕೃತ ಸಹಕಾರ ಸಂಸ್ಥೆಗಳ (PACS) ಮೂಲಕ ಸಾಲ ಪಡೆಯಬೇಕು.'
      UNION ALL SELECT 5, 'ಅಸ್ತಿತ್ವದ ಸಾಲ ಖಾತೆ NPA ಎಂದು ವರ್ಗೀಕರಿಸಲ್ಪಟ್ಟಿರಬಾರದು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'zero-percent-interest-agricultural-credit'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land ownership documents', 'ಭೂ ಮಾಲೀಕತ್ವ ದಾಖಲೆಗಳು'
      UNION ALL SELECT 'Bank passbook', 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್'
      UNION ALL SELECT 'No Objection Certificate (if required)', 'ಅನಾಪತ್ತಿ ಪ್ರಮಾಣಪತ್ರ (ಅಗತ್ಯವಿದ್ದಲ್ಲಿ)') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'zero-percent-interest-agricultural-credit'
JOIN (SELECT 1 sno, 'ಸ್ಥಳೀಯ PACS ಅಥವಾ DCC ಬ್ಯಾಂಕ್‌ಗೆ ಭೇಟಿ ನೀಡಿ.' txt
      UNION ALL SELECT 2, 'ಸಾಲ ಅರ್ಜಿ ನಮೂನೆ ತುಂಬಿ ಭೂ ಮೌಲ್ಯಮಾಪನ ದಾಖಲೆ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ಸಾಲ ಅನುಮೋದಿಸಿ ನೇರವಾಗಿ ಖಾತೆಗೆ ಜಮಾ ಮಾಡಲಾಗುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 13. PKVY
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'paramparagat-krishi-vikas-yojana'
JOIN (SELECT 1 so, '100% ರಾಸಾಯನಿಕ ರಹಿತ ಕೃಷಿ ಅಳವಡಿಕೆಗೆ ಆರ್ಥಿಕ ನೆರವು.' txt
      UNION ALL SELECT 2, 'ಸಾವಯವ ಪ್ರಮಾಣೀಕರಣ ಮತ್ತು ಬ್ರ್ಯಾಂಡ್ ನಿರ್ಮಾಣಕ್ಕೆ ನಿಧಿ.'
      UNION ALL SELECT 3, 'ಸಾವಯವ ಉತ್ಪನ್ನಗಳಿಗೆ ನೇರ ಮಾರುಕಟ್ಟೆ ಪ್ರವೇಶ ಸ್ಥಾಪಿಸಲು ನೆರವು.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'paramparagat-krishi-vikas-yojana'
JOIN (SELECT 1 so, 'ರಾಸಾಯನಿಕ ರಹಿತ ಕೃಷಿ ಅಳವಡಿಸಲು ಸಿದ್ಧರಾದ ಯಾವುದೇ ರೈತ ಅಥವಾ ಸಂಸ್ಥಾ ಕೃಷಿ.' txt
      UNION ALL SELECT 2, 'ಒಬ್ಬ ರೈತನಿಗೆ ಗರಿಷ್ಠ 2 ಹೆಕ್ಟೇರ್‌ಗೆ ಮಾತ್ರ ಹಣಕಾಸು ಪ್ರೋತ್ಸಾಹ.'
      UNION ALL SELECT 3, 'ಕನಿಷ್ಠ 50 ರೈತರ ಒಂದು ಸ್ಥಳೀಯ ಗುಂಪಿನಲ್ಲಿ (ಸರಿಸುಮಾರು 20 ಹೆಕ್ಟೇರ್) ಸೇರಿ ಅಥವಾ ರಚಿಸಬೇಕು.'
      UNION ALL SELECT 4, 'ಒಟ್ಟು ಬಜೆಟ್‌ನ ಕನಿಷ್ಠ 30% ಮಹಿಳಾ ಫಲಾನುಭವಿಗಳಿಗೆ ಮೀಸಲು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'paramparagat-krishi-vikas-yojana'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Land records', 'ಭೂ ದಾಖಲೆಗಳು'
      UNION ALL SELECT 'Cluster membership details', 'ಗುಂಪು ಸದಸ್ಯತ್ವ ವಿವರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'paramparagat-krishi-vikas-yojana'
JOIN (SELECT 1 sno, 'ಸ್ಥಳೀಯ ರೈತರೊಂದಿಗೆ ಸೇರಿ 50 ಸದಸ್ಯರ ಗುಂಪು ರಚಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಗುಂಪಿನ ಪ್ರಸ್ತಾವನೆ ಸಹಿತ ಸ್ಥಳೀಯ ಕೃಷಿ ವಿಸ್ತರಣಾ ಕಚೇರಿ ಸಂಪರ್ಕಿಸಿ.'
      UNION ALL SELECT 3, 'PGS-India (ಭಾಗವಹಿಸುವ ಖಾತರಿ ವ್ಯವಸ್ಥೆ) ಅಡಿ ನೋಂದಣಿ ಮಾಡಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 14. NMNF
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'national-mission-on-natural-farming'
JOIN (SELECT 1 so, '2 ವರ್ಷ ಎಕರೆಗೆ ₹4,000 ಫಲಿತಾಂಶ ಆಧಾರಿತ ಅಳವಡಿಕೆ ಪ್ರೋತ್ಸಾಹ (ಗರಿಷ್ಠ 1 ಎಕರೆ).' txt
      UNION ALL SELECT 2, 'ತೋಟದ ನೈಸರ್ಗಿಕ ತಯಾರಿಕೆ ಮತ್ತು ಜಾನುವಾರು ಸಂರಕ್ಷಣೆಗೆ ಅನುದಾನ.'
      UNION ALL SELECT 3, 'ಜೈವಿಕ ಸಂಪನ್ಮೂಲ ಕೇಂದ್ರ (BRC) ಮೂಲಕ ತಾಂತ್ರಿಕ ನೆರವು, ಕ್ಷೇತ್ರ ಮಾರ್ಗದರ್ಶನ ಮತ್ತು ತರಬೇತಿ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'national-mission-on-natural-farming'
JOIN (SELECT 1 so, 'ಕೃತಕ ರಸಾಯನಿಕ ಮತ್ತು GMO ಬೀಜ ಬಿಟ್ಟು ನೈಸರ್ಗಿಕ ಕೃಷಿಗೆ ಪರಿವರ್ತಿತರಾಗಲು ಸಿದ್ಧರಾಗಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಸಣ್ಣ ಮತ್ತು ಅತಿ ಸಣ್ಣ ರೈತರಿಗೆ (2 ಹೆಕ್ಟೇರ್ ವರೆಗೆ) ಮತ್ತು ಬುಡಕಟ್ಟು ಸಮುದಾಯಕ್ಕೆ ಆದ್ಯತೆ.'
      UNION ALL SELECT 3, 'ಅಧಿಕೃತ ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ನೋಂದಾಯಿಸಿ, PM-ಕಿಸಾನ್ ದತ್ತಾಂಶಕ್ಕೆ ಪ್ರೊಫೈಲ್ ಲಿಂಕ್ ಮಾಡಬೇಕು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'national-mission-on-natural-farming'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'PM-Kisan ID', 'PM-ಕಿಸಾನ್ ಗುರುತಿನ ಸಂಖ್ಯೆ'
      UNION ALL SELECT 'Land details', 'ಭೂಮಿ ವಿವರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'national-mission-on-natural-farming'
JOIN (SELECT 1 sno, 'ಅಧಿಕೃತ NMNF ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ನೋಂದಾಯಿಸಿ.' txt
      UNION ALL SELECT 2, 'PM-ಕಿಸಾನ್ ದತ್ತಾಂಶ ಲಿಂಕ್ ಖಚಿತಪಡಿಸಿ.'
      UNION ALL SELECT 3, 'ಸ್ಥಳೀಯ BRC ತರಬೇತಿಯಲ್ಲಿ ಭಾಗವಹಿಸಿ, ಕೃಷಿ ಪದ್ಧತಿ ಬದಲಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 15. Karnataka Raitha Suraksha PMFBY
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'karnataka-raitha-suraksha-pmfby'
JOIN (SELECT 1 so, 'ಕಡಿಮೆ ಸಬ್ಸಿಡಿ ಪ್ರೀಮಿಯಂ (ಖಾರಿಫ್ 2%, ರಬಿ 1.5%, ವಾಣಿಜ್ಯ 5%).' txt
      UNION ALL SELECT 2, 'ಬಿತ್ತನೆ ತಡೆ, ನಿಂತ ಬೆಳೆ ಹಾನಿ ಮತ್ತು ಸ್ಥಳೀಯ ವಿಪತ್ತು ಒಳಗೊಳ್ಳುತ್ತದೆ.'
      UNION ALL SELECT 3, 'ಕೊಯ್ಲಿನ ನಂತರ 14 ದಿನಗಳ ನಷ್ಟ ರಕ್ಷಣೆ.'
      UNION ALL SELECT 4, 'ಸಾಲ ಸಂಕಷ್ಟ ತಡೆಯಲು ಆದಾಯ ಸ್ಥಿರೀಕರಣ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'karnataka-raitha-suraksha-pmfby'
JOIN (SELECT 1 so, 'ಕರ್ನಾಟಕದಲ್ಲಿ ಅಧಿಸೂಚಿತ ಬೆಳೆ ಬೆಳೆಯುವ ಎಲ್ಲ ರೈತರು (ಭೂ ಮಾಲೀಕ, ಬಾಡಿಗೆ ಮತ್ತು ಪಾಲು ರೈತ).' txt
      UNION ALL SELECT 2, 'ಬೆಳೆಯ ಮೇಲೆ ನಿರ್ದಿಷ್ಟ ಆರ್ಥಿಕ ಆಸಕ್ತಿ ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 3, 'ನೋಂದಣಿ ಸಂಪೂರ್ಣ ಸ್ವಯಂಪ್ರೇರಿತ.'
      UNION ALL SELECT 4, 'ಅದೇ ನಷ್ಟಕ್ಕೆ ಬೇರೆ ಪರಿಹಾರ ಪಡೆದಿದ್ದಲ್ಲಿ ಕ್ಲೈಮ್ ಮಾಡಲಾಗದು.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'karnataka-raitha-suraksha-pmfby'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Bank account passbook (Aadhaar linked)', 'ಬ್ಯಾಂಕ್ ಖಾತೆ ಪಾಸ್‌ಬುಕ್ (ಆಧಾರ್ ಸಂಯೋಜಿತ)'
      UNION ALL SELECT 'Land records (RTC/Pahani)', 'ಭೂ ದಾಖಲೆಗಳು (RTC/ಪಹಣಿ)'
      UNION ALL SELECT 'Crop Sowing Certificate (Self-declaration or Dept. issued)', 'ಬೆಳೆ ಬಿತ್ತನೆ ಪ್ರಮಾಣಪತ್ರ (ಸ್ವ-ಘೋಷಣೆ ಅಥವಾ ಇಲಾಖೆ ನೀಡಿದ)') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'karnataka-raitha-suraksha-pmfby'
JOIN (SELECT 1 sno, 'ಗ್ರಾಮ ಒನ್, ಕರ್ನಾಟಕ ಒನ್, CSC ಅಥವಾ ರಾಷ್ಟ್ರೀಕೃತ ಬ್ಯಾಂಕ್ ಮೂಲಕ ನೋಂದಾಯಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಭೂ ವಿವರ ಮತ್ತು ಬೆಳೆ ಬಿತ್ತನೆ ಪ್ರಮಾಣಪತ್ರ ಸಲ್ಲಿಸಿ.'
      UNION ALL SELECT 3, 'ನೋಂದಣಿ ಪೂರ್ಣಗೊಳಿಸಲು ಅಲ್ಪ ಪ್ರೀಮಿಯಂ ಪಾವತಿಸಿ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 16. Ganga Kalyana
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'ganga-kalyana-scheme'
JOIN (SELECT 1 so, 'ಕೊಳವೆ ಬಾವಿ ಕೊರೆಯುವಿಕೆ, ಪಂಪ್ ಅಳವಡಿಕೆ ಮತ್ತು ವಿದ್ಯುದೀಕರಣಕ್ಕೆ 100% ಅನುದಾನ.' txt
      UNION ALL SELECT 2, 'ನೀರಿನ ಒತ್ತಡ ಹೆಚ್ಚಿರುವ ಜಿಲ್ಲೆಗಳಲ್ಲಿ ₹4.75 ಲಕ್ಷ, ಇತರ ಕಡೆ ₹3.75 ಲಕ್ಷ ಹಣಕಾಸು ಪ್ಯಾಕೇಜ್.'
      UNION ALL SELECT 3, 'ಕರಾವಳಿ/ಗುಡ್ಡಗಾಡು ಪ್ರದೇಶಕ್ಕೆ ತೆರೆದ ಬಾವಿ ನಿರ್ಮಾಣ.'
      UNION ALL SELECT 4, '8+ ಎಕರೆ ಹೊಂದಿರುವ ರೈತ ಗುಂಪಿಗೆ ಸಮುದಾಯ/ಲಿಫ್ಟ್ ನೀರಾವರಿ ಯೋಜನೆ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'ganga-kalyana-scheme'
JOIN (SELECT 1 so, 'SC, ST, OBC (ವರ್ಗ 1, 2A, 3A, 3B) ಅಥವಾ ಧಾರ್ಮಿಕ ಅಲ್ಪಸಂಖ್ಯಾತ ವರ್ಗಕ್ಕೆ ಸೇರಿರಬೇಕು.' txt
      UNION ALL SELECT 2, 'ಕರ್ನಾಟಕದ ಶಾಶ್ವತ ನಿವಾಸಿ ಮತ್ತು ಸಣ್ಣ/ಅತಿ ಸಣ್ಣ ರೈತರಾಗಿರಬೇಕು.'
      UNION ALL SELECT 3, '1.5 ರಿಂದ 5 ಎಕರೆ ಒಣ ಭೂಮಿ ಹೊಂದಿರಬೇಕು (ಗುಡ್ಡ/ಕರಾವಳಿ ಜಿಲ್ಲೆಗಳಲ್ಲಿ 1 ಎಕರೆ).'
      UNION ALL SELECT 4, 'ವಾರ್ಷಿಕ ಕುಟುಂಬ ಆದಾಯ ₹6.00 ಲಕ್ಷ ಮೀರಬಾರದು.'
      UNION ALL SELECT 5, 'ವಯಸ್ಸು ಕನಿಷ್ಠ 18 ವರ್ಷ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'ganga-kalyana-scheme'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'Caste Certificate', 'ಜಾತಿ ಪ್ರಮಾಣಪತ್ರ'
      UNION ALL SELECT 'Income Certificate', 'ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ'
      UNION ALL SELECT 'Land records (RTC)', 'ಭೂ ದಾಖಲೆಗಳು (RTC)'
      UNION ALL SELECT 'Small/Marginal Farmer Certificate', 'ಸಣ್ಣ/ಅತಿ ಸಣ್ಣ ರೈತ ಪ್ರಮಾಣಪತ್ರ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'ganga-kalyana-scheme'
JOIN (SELECT 1 sno, 'ವರ್ಗಕ್ಕೆ ಅನುಸಾರ ಅಭಿವೃದ್ಧಿ ನಿಗಮ ಪೋರ್ಟಲ್‌ಗೆ (ಉದಾ: KMDC, KDDC) ಭೇಟಿ ನೀಡಿ.' txt
      UNION ALL SELECT 2, 'ಆನ್‌ಲೈನ್ ಅರ್ಜಿ ತುಂಬಿ ಪ್ರಮಾಣಪತ್ರಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.'
      UNION ALL SELECT 3, 'ಆಯ್ಕೆ ಜಿಲ್ಲಾ ಮಟ್ಟದ ಸಮಿತಿಯಿಂದ ಅಂತಿಮಗೊಳ್ಳುತ್ತದೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- =====================================================================
-- 17. Krishi Vistara & Siri Dhanya Promotion
-- =====================================================================
INSERT INTO scheme_benefit_translations (benefit_id, lang, benefit)
SELECT b.id, 'kn', kn.txt FROM scheme_benefits b
JOIN schemes s ON s.id = b.scheme_id AND s.slug = 'krishi-vistara-siri-dhanya-promotion'
JOIN (SELECT 1 so, 'ಬೆಳೆ ಸಂಸ್ಕರಣ, ಶ್ರೇಣೀಕರಣ ಮತ್ತು ಪ್ಯಾಕೇಜಿಂಗ್ ಘಟಕ ಸ್ಥಾಪಿಸಲು ಅನುದಾನ.' txt
      UNION ALL SELECT 2, 'ಕೃಷಿ ತ್ಯಾಜ್ಯವನ್ನು ಸಾವಯವ ಸಂಪನ್ಮೂಲಗಳಾಗಿ ಮರುಬಳಕೆ ಮಾಡಲು ಆರ್ಥಿಕ ಬೆಂಬಲ.'
      UNION ALL SELECT 3, 'ರೈತ ಸಿರಿ ಅಡಿ ಸಿರಿಧಾನ್ಯ ಬೆಳೆಗಾರರಿಗೆ ಹೆಕ್ಟೇರ್‌ಗೆ ₹10,000 ಪ್ರೋತ್ಸಾಹ.'
      UNION ALL SELECT 4, 'ಮಣ್ಣು ಪುನಃಸ್ಥಾಪನೆ ಮತ್ತು AWD ನೀರಾವರಿ ಮಾದರಿಗಳಿಗೆ ಸಹಾಯಧನ.'
      UNION ALL SELECT 5, 'ಮಧ್ಯವರ್ತಿ ತಪ್ಪಿಸಲು ನೇರ ಮಾರುಕಟ್ಟೆ ಸಂಪರ್ಕ.') kn ON kn.so = b.sort_order
ON DUPLICATE KEY UPDATE benefit = VALUES(benefit);

INSERT INTO scheme_eligibility_translations (eligibility_id, lang, criteria)
SELECT e.id, 'kn', kn.txt FROM scheme_eligibility e
JOIN schemes s ON s.id = e.scheme_id AND s.slug = 'krishi-vistara-siri-dhanya-promotion'
JOIN (SELECT 1 so, 'ಕರ್ನಾಟಕದಲ್ಲಿ ಸಕ್ರಿಯವಾಗಿ ಕೃಷಿ ಮಾಡುವ ನಿವಾಸಿ ರೈತರು.' txt
      UNION ALL SELECT 2, 'ಮಾನ್ಯ FRUITS ID ಹೊಂದಿರಬೇಕು.'
      UNION ALL SELECT 3, 'ಸಣ್ಣ/ಅತಿ ಸಣ್ಣ ರೈತರು, ಗ್ರಾಮೀಣ ಯುವಕರು ಮತ್ತು ಕೃಷಿ ಉದ್ಯಮಿಗಳನ್ನು ಗುರಿ ಮಾಡಲಾಗಿದೆ.'
      UNION ALL SELECT 4, 'ಸಿರಿಧಾನ್ಯ ಪ್ರೋತ್ಸಾಹಕ್ಕೆ ಕನಿಷ್ಠ 1 ಎಕರೆ ಭೂಮಿ ಹಿಡುವಳಿ ಅಗತ್ಯ.'
      UNION ALL SELECT 5, 'ಸಮುದಾಯ ಮೂಲಸೌಕರ್ಯಕ್ಕೆ FPO ಮತ್ತು ಜಂಟಿ ಹೊಣೆ ಗುಂಪಿಗೆ ಆದ್ಯತೆ.') kn ON kn.so = e.sort_order
ON DUPLICATE KEY UPDATE criteria = VALUES(criteria);

INSERT INTO scheme_document_translations (document_id, lang, document)
SELECT d.id, 'kn', kn.txt FROM scheme_documents d
JOIN schemes s ON s.id = d.scheme_id AND s.slug = 'krishi-vistara-siri-dhanya-promotion'
JOIN (SELECT 'Aadhaar Card' en, 'ಆಧಾರ್ ಕಾರ್ಡ್' txt
      UNION ALL SELECT 'FRUITS ID', 'FRUITS ಗುರುತಿನ ಸಂಖ್ಯೆ'
      UNION ALL SELECT 'Land records (RTC)', 'ಭೂ ದಾಖಲೆಗಳು (RTC)'
      UNION ALL SELECT 'Project proposal/quotation for processing units', 'ಸಂಸ್ಕರಣ ಘಟಕಕ್ಕೆ ಯೋಜನಾ ಪ್ರಸ್ತಾವನೆ/ದರಪಟ್ಟಿ') kn ON kn.en = d.document
ON DUPLICATE KEY UPDATE document = VALUES(document);

INSERT INTO scheme_step_translations (step_id, lang, instruction)
SELECT st.id, 'kn', kn.txt FROM scheme_steps st
JOIN schemes s ON s.id = st.scheme_id AND s.slug = 'krishi-vistara-siri-dhanya-promotion'
JOIN (SELECT 1 sno, 'ಕರ್ನಾಟಕ ರಾಜ್ಯ ಕೃಷಿ ಇಲಾಖೆ ಪೋರ್ಟಲ್ (ರೈತ ಮಿತ್ರ) ಮೂಲಕ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.' txt
      UNION ALL SELECT 2, 'ಮೂಲಸೌಕರ್ಯಕ್ಕೆ ವ್ಯವಹಾರ ಪ್ರಸ್ತಾವನೆ ಸಲ್ಲಿಸಿ ಅಥವಾ ಸಿರಿಧಾನ್ಯ ಬೆಳೆ ನೋಂದಾಯಿಸಿ.'
      UNION ALL SELECT 3, 'ಕ್ಷೇತ್ರ ಪರಿಶೀಲನೆ ಮತ್ತು ಬಜೆಟ್ ಲಭ್ಯತೆಗೆ ಅನುಸಾರ ಅನುಮೋದನೆ.') kn ON kn.sno = st.step_no
ON DUPLICATE KEY UPDATE instruction = VALUES(instruction);

-- ─────────────────────────────────────────────────────────────────────────────
-- Sanity check
-- ─────────────────────────────────────────────────────────────────────────────
SELECT 'benefit_translations'    AS tbl, COUNT(*) AS rows FROM scheme_benefit_translations WHERE lang='kn'
UNION ALL
SELECT 'eligibility_translations', COUNT(*) FROM scheme_eligibility_translations WHERE lang='kn'
UNION ALL
SELECT 'document_translations',    COUNT(*) FROM scheme_document_translations   WHERE lang='kn'
UNION ALL
SELECT 'step_translations',        COUNT(*) FROM scheme_step_translations        WHERE lang='kn';
