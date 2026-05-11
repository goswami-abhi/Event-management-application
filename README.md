# 📅 Event Management App

A Flutter-based Event Management Application built using **GetX (State Management)**, **MVC Architecture**, and **Firebase Backend**.

This application allows users to create events, register for events, and manage their participation — all under a single user role system (No Admin Role).

---

## 🚀 Features

### 🔐 Authentication
- User Registration (Email & Password)
- User Login
- Secure Logout
- Firebase Authentication integration

---

### 👤 User Profile
- View Profile Information
- Edit Profile (Name, Phone, Bio, Profile Image)
- Track:
    - Total Events Created
    - Total Events Joined
- Account activity timestamps

---

### 📅 Event Management

#### ➕ Create Event
- Add event title, description, date, time, location
- Set maximum participant limit
- Automatically track event creator
- Real-time event visibility

#### 📋 View Events
- View all available events
- See:
    - Event details
    - Available seats
    - Participant count

#### 📝 Register for Event
- Prevent duplicate registrations
- Capacity validation
- Automatically update participant count
- Track joined events

#### ❌ Cancel Registration
- Cancel event participation
- Automatically update participant count

#### 🗑 Delete Event (Ownership Based)
- Users can delete only events they created
- Related registrations are removed automatically

---

## 🏗 Architecture

- **Frontend:** Flutter
- **State Management:** GetX
- **Architecture Pattern:** MVC
- **Backend:** Firebase Authentication & Cloud Firestore

### Data Flow:
View → Controller → Repository → Firebase

---

## 🗄 Database Schema (Firestore)

### Users Collection

users
- uid
- name
- email
- phone (optional)
- profileImage (optional)
- bio (optional)
- isActive (boolean)
- totalEventsCreated (number)
- totalEventsJoined (number)
- createdAt (timestamp)
- updatedAt (timestamp)
- lastLoginAt (timestamp)

---

### Events Collection

events
- title
- description
- date
- time
- location
- maxParticipants
- currentParticipants
- createdBy (userId)
- createdAt (timestamp)

---

### Registrations Collection

registrations
- eventId
- userId
- status (registered | cancelled)
- registeredAt (timestamp)

---

## 🔐 Security Rules

- Only authenticated users can access the app.
- Users can edit only their own profile.
- Users can delete only events they created.
- Users can cancel only their own registrations.
- Ownership validation is enforced using Firestore security rules.

---

## 📱 Screens

- Splash Screen
- Login Screen
- Register Screen
- User Dashboard
- Event List Screen
- Event Detail Screen
- Create Event Screen
- My Events Screen
- Profile Screen

---

## 💡 Key Highlights

- Single-role clean architecture
- Ownership-based security
- Scalable Firestore schema
- Production-ready structure
- Interview-friendly project
- Real-world event workflow implementation

---

## 📦 Installation

1. Clone the repository
2. Run `flutter pub get`
3. Configure Firebase (Authentication + Firestore)
4. Run the app using:

```
flutter run
```

---

## 🎯 Project Purpose

This project demonstrates:
- Clean MVC architecture using GetX
- Firebase Authentication integration
- Firestore database design
- Event-based application workflow
- Secure and scalable system design

---
