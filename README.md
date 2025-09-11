
# SkillChain – Professional Certification System

SkillChain is a **decentralized skill verification and certification platform** built on the Stacks blockchain.
It enables trusted issuers to certify professionals’ skills, while endorsements and blockchain-backed records ensure authenticity, transparency, and resilience against fraud.

---

## 🚀 Features

* **Decentralized Certification**

  * Issue, renew, and revoke skill certifications.
  * Certificates include details such as skill name, category, level, description, and evidence.

* **Endorsements System**

  * Users can endorse certifications with comments.
  * Endorsements are stored on-chain to strengthen trust.

* **Validity & Renewal**

  * Certifications expire after a set period (\~1 year).
  * Renewal requires minimum endorsements to ensure continued relevance.

* **Category Tracking**

  * Certifications are grouped by skill categories.
  * Stats track active and total certifications.

* **Issuer Authorization**

  * Only verified issuers can issue certifications.
  * Contract owner manages the whitelist of issuers.

* **Trustless Verification**

  * Any user can query the blockchain to verify a skill and its level.

---

## 📦 Contract Components

### Constants

* **Certification Levels:** Beginner → Expert (`LEVEL_BEGINNER` to `LEVEL_EXPERT`)
* **Errors:** Unauthorized, not found, expired, insufficient endorsements, etc.

### Data Structures

* **certifications:** Stores issued certificates.
* **authorized-issuers:** Whitelisted issuers with specialization info.
* **user-certifications:** Links users to their certifications.
* **skill-endorsements:** Records endorsements per certificate.
* **skill-categories:** Tracks stats by category.

### Key Functions

#### Public

* `authorize-issuer(...)` – Contract owner authorizes new issuers.
* `issue-certification(...)` – Authorized issuer issues a certification.
* `endorse-skill(...)` – Users endorse a skill certification.
* `renew-certification(...)` – Issuer renews certification (requires endorsements).
* `revoke-certification(...)` – Issuer revokes certification.

#### Read-only

* `get-certification(cert-id)` – Fetch certification details.
* `get-user-certifications(user)` – List certifications owned by a user.
* `verify-skill(holder, skill, min-level)` – Check if a user has a valid certification for a skill at or above a level.
* `get-platform-stats()` – Returns overall system statistics.

---

## 🛠️ Usage

### 1. Authorize an Issuer

```clarity
(contract-call? .skillchain authorize-issuer 'SP123... "DataCamp" "Data Science")
```

### 2. Issue a Certification

```clarity
(contract-call? .skillchain issue-certification 
  'SP456... "Python" "Programming" u2 "Intermediate Python skills" "QmHash123..."
)
```

### 3. Endorse a Certification

```clarity
(contract-call? .skillchain endorse-skill u1 "Strong project experience in Python")
```

### 4. Renew Certification

```clarity
(contract-call? .skillchain renew-certification u1 "QmNewEvidenceHash...")
```

### 5. Verify a Skill

```clarity
(contract-call? .skillchain verify-skill 'SP456... "Python" u2)
```

---

## 📊 Platform Stats Example

```clarity
(contract-call? .skillchain get-platform-stats)
;; { total-certifications: u15, min-endorsements: u3, validity-period: u52560 }
```

---

## 🔐 Access Control

* **Contract Owner:**

  * Can authorize issuers.
* **Authorized Issuers:**

  * Can issue, renew, and revoke certifications.
* **Any User:**

  * Can endorse certifications.
  * Can verify skills and query stats.

---

## ✅ Roadmap

* [ ] NFT-based certificates for public display.
* [ ] Cross-chain verification support.
* [ ] Gamification for endorsements (badges, levels).
* [ ] DAO governance for issuer management.

---

## 📜 License

This project is licensed under the **MIT License**.
