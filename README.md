# 🏥 MediLedger – Decentralized Medical Records Management

## Overview

MediLedger is a blockchain-based hospital management system that enables **secure**, **permissioned**, and **tamper-proof** medical record sharing between **patients** and **hospitals**.
It ensures that patients maintain control over their data, while hospitals can request, access, and update records only with explicit patient approval.

Records are stored using **IPFS** (InterPlanetary File System) for decentralized and reliable storage, with metadata and access controls maintained on-chain via a smart contract.

---

## 🎭 Actors in the System

1. **Patients**

   * Can register on MediLedger with a unique ID.
   * Own and control access to their medical records.
   * Can approve or revoke hospital access.
   * Can view their own records at any time.

2. **Hospitals**

   * Register with a unique ID.
   * Can request access to patient records.
   * Can append new records to a patient's history (if authorized).
   * Operate under an **access request limit**, after which they must pay a **subscription fee**.

---

## 🔄 Workflow

1. **Registration**

   * **Patients** and **hospitals** create accounts on MediLedger.
   * Each is assigned a **unique UUID** for identification.
   * The mapping between Ethereum addresses and UUIDs is stored on-chain for fast lookups.

2. **Access Requests**

   * A hospital requests access to a patient's medical records using the patient's UUID.
   * Requests are counted, and if the hospital exceeds the **access request limit**, it must pay a **subscription fee** to continue making requests.
   * The patient must approve the hospital before it can view or update their records.

3. **Approval & Access**

   * Patients can **grant** or **revoke** access to hospitals at any time.
   * Only hospitals with active approval can add new records to the patient’s history.

4. **Record Management**

   * Records are stored as encrypted **IPFS CIDs**.
   * Patients and authorized hospitals can retrieve the full history.
   * New records can only be added by an approved hospital.

5. **Decentralized Storage**

   * Medical data is **not stored directly on-chain** (for cost and privacy reasons).
   * Instead, encrypted medical data is stored on **IPFS**.
   * The blockchain only stores IPFS hashes and permissions.

---

## 💡 Key Features

* **On-chain Identity**: Unique UUID mapping for both patients and hospitals.
* **Patient-Controlled Access**: Hospitals need explicit patient approval.
* **Subscription & Threshold System**: Hospitals have a free request limit, then must pay to continue.
* **Immutable Audit Trail**: All actions are logged via blockchain events.
* **Decentralized Storage**: IPFS ensures data availability and resilience.
* **Permissioned Record Updates**: Hospitals can only add records if granted access.

---

## ⚙️ Smart Contract Functions

### Patient Functions

* `registerPatient(string _name, string uuid)` – Registers a new patient.
* `grantAccess(string hospitalId, string patientId)` – Grants a hospital permission.
* `revokeAccess(string hospitalId, string patientId)` – Revokes hospital access.
* `getRecords(string patientId)` – Views own or approved records.

### Hospital Functions

* `registerHospital(string uuid, string _hospitalName)` – Registers a hospital.
* `requestAccess(string patientId)` – Requests patient data (subject to limits/subscription).
* `addRecord(string patientId, string ipfsHash)` – Appends a new encrypted record to patient history.

### Utility Functions

* `verifyPatient(string patientId)` – Checks if a patient exists.
* `verifyHospital(string hospitalId)` – Checks if a hospital exists.

---

## 🛠 Example Usage

**Example Flow:**

1. **Patient Alice registers** with UUID `"alice-001"`.
2. **Hospital Bob’s Clinic registers** with UUID `"bobclinic-123"`.
3. Bob requests Alice's records.
4. Alice grants access.
5. Bob uploads an encrypted malaria diagnosis to IPFS and stores the CID on-chain.
6. Alice views her updated medical history.

---

## 📜 Events

The contract emits the following events for tracking activity:

* `PatientRegistered(patientId)`
* `HospitalRegistered(hospitalId)`
* `AccessRequested(hospitalId, patientId, timestamp)`
* `AccessGranted(hospitalId, patientId, timestamp)`
* `AccessRevoked(hospitalId, patientId, timestamp)`
* `PatientRecordAdded(patientId, hospitalId, ipfsHash, timestamp)`

---

## 🔒 Security & Privacy

* Patients maintain **full control** over who can view/update their records.
* Only encrypted IPFS hashes are stored on-chain.
* No raw medical data is ever stored on Ethereum.
* All actions are permission-checked to prevent unauthorized access.

---

## 📦 Deployment Parameters

When deploying the contract, you must set:

* `_accessRequestLimit` – Max free requests per hospital.
* `_subscriptionFee` – Fee required when exceeding the request limit.

Example:

```solidity
mediLedger contract = new mediLedger(10, 0.05 ether);
```

---

## 🚀 Future Improvements

* Integration with zero-knowledge proofs for selective disclosure.
* Role-based hospital accounts (specialists, admins, etc.).
* Multi-signature patient approval for sensitive records.
* Frontend DApp for ease of use.

