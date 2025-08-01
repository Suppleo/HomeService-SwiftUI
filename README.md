# 🏡 Home Service Management System

A comprehensive Web + Mobile application designed to connect customers with home service providers (cleaning, cooking, childcare). Developed by team **Five Little Monkeys** for university capstone purposes.

## 📋 Table of Contents

- [Overview](#overview)
- [Objective](#objective)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Core Features](#core-features)
- [Project Structure](#project-structure)
- [Installation & Setup](#installation--setup)
- [API Documentation](#api-documentation)
- [Key Components](#key-components)
- [Limitations](#limitations)
- [Contributors](#contributors)

## 🎯 Overview

The Home Service Management System modernizes the way users book and manage home services by offering a structured, transparent, and user-friendly digital platform. The system enhances convenience, service quality, and provider accountability through its comprehensive feature set.

## 💡 Objective

To create a seamless digital platform that:

- Connects customers with reliable home service providers
- Streamlines the booking and payment process
- Provides transparent service tracking and feedback systems
- Offers comprehensive admin controls and analytics
- Supports multiple languages (English & Vietnamese)

## 🛠 Tech Stack

### Frontend

- **iOS App**: SwiftUI (iOS 13.0+)
- **Web App**: React

### Backend

- **API**: C# (.NET)
- **Database**: PostgreSQL
- **Base URL**: `https://monkey5-backend.onrender.com/api/`

### Development Tools

- **IDE**: Xcode, Visual Studio
- **Version Control**: Git
- **API Testing**: Postman
- **Dependencies**: CocoaPods

### Third-Party Integrations

- **Payment**: MoMo Payment SDK
- **Authentication**: Google Sign-In
- **Localization**: Custom Language Manager

## 🏗 Architecture

### iOS App Structure

```
HomeService/
├── Views/                 # SwiftUI Views
│   ├── HomeView.swift    # Main dashboard
│   ├── LoginView.swift   # Authentication
│   ├── AccountView.swift # User profile
│   ├── ActivityView.swift # Service tracking
│   └── ...              # Service-specific views
├── Models/               # Data models
│   ├── User.swift       # User entity
│   ├── Service.swift    # Service definitions
│   ├── BookingModel.swift # Booking data
│   └── ...             # Service-specific models
├── API/                 # Network layer
│   └── APIService.swift # REST API client
├── Components/          # Reusable components
│   ├── SessionManager.swift # User session management
│   └── PhoneNumberField.swift # Custom input field
└── LanguageManager.swift # Multi-language support
```

## ✨ Core Features

### 🔐 Authentication & User Profiles

- Email/password registration and login
- Google Sign-In integration
- User profile management
- Session management with token-based authentication

### 📅 Service Booking & Scheduling

- **Cleaning Services**: On-demand and monthly cleaning options
- **Child Care**: Professional childcare booking
- **Home Cooking**: Meal preparation services
- Real-time availability checking
- Flexible scheduling system

### 👷 Employee Management

- Employee availability tracking
- Task assignment and reassignment
- Leave request handling
- Performance monitoring

### 💳 Online Payment System

- **MoMo Payment** integration
- Multiple payment methods
- Secure transaction processing
- Payment confirmation and receipts

### ⭐ Ratings & Feedback System

- Service rating after completion
- Customer feedback collection
- Provider performance tracking
- Quality assurance metrics

### 📊 Admin Dashboard & Analytics

- Comprehensive admin controls
- Service analytics and reporting
- User management
- System monitoring

### 📥 Leave Requests & Task Reassignment

- Employee leave management
- Automatic task reassignment
- Service continuity assurance

### 📢 Notifications & Complaint Handling

- Push notifications for service updates
- Complaint management system
- Customer support integration

### 🌐 Multi-Language Support

- **English** and **Vietnamese** localization
- Dynamic language switching
- Localized content and UI

## 📁 Project Structure

### Key Files & Directories

#### Core Application

- `HomeServiceApp.swift` - Main app entry point
- `AppDelegate.swift` - App lifecycle and third-party integrations
- `Main.swift` - Application initialization

#### Views (SwiftUI)

- `HomeView.swift` - Main dashboard with service categories
- `LoginView.swift` - User authentication
- `Register.swift` - User registration
- `AccountView.swift` - User profile and settings
- `ActivityView.swift` - Service tracking and history
- `ConfirmAndPayView.swift` - Payment processing
- `WorkingTimeView.swift` - Employee scheduling

#### Service-Specific Views

- `CleaningServiceView.swift` - Cleaning service booking
- `ChildCareView.swift` - Childcare service booking
- `CookingServiceView.swift` - Cooking service booking
- `OnDemandCleaningView.swift` - On-demand cleaning
- `MonthlyCleaningView.swift` - Monthly cleaning plans

#### Models

- `User.swift` - User entity with authentication data
- `Service.swift` - Service definitions and pricing
- `BookingModel.swift` - Booking data structure
- `Location.swift` - Location and address management
- Service-specific models for cleaning, childcare, and cooking

#### API & Networking

- `APIService.swift` - REST API client with authentication
- Base URL: `https://monkey5-backend.onrender.com/api/`
- Token-based authentication
- Comprehensive error handling

#### Components

- `SessionManager.swift` - User session and token management
- `PhoneNumberField.swift` - Custom phone number input
- `GoogleSignInManager.swift` - Google authentication integration

#### Localization

- `LanguageManager.swift` - Multi-language support system
- Support for English and Vietnamese
- Dynamic language switching

## 🚀 Installation & Setup

### Prerequisites

- Xcode 12.0 or later
- iOS 13.0+ deployment target
- CocoaPods installed
- Valid Apple Developer account

### Installation Steps

1. **Clone the repository**

   ```bash
   git clone [repository-url]
   cd HomeService
   ```

2. **Install dependencies**

   ```bash
   pod install
   ```

3. **Open the project**

   ```bash
   open HomeService.xcworkspace
   ```

4. **Configure third-party services**

   - Set up Google Sign-In credentials
   - Configure MoMo Payment SDK
   - Update API endpoints if needed

5. **Build and run**
   - Select your target device/simulator
   - Press `Cmd + R` to build and run

### Configuration

#### API Configuration

The app connects to the backend API at:

```
https://monkey5-backend.onrender.com/api/
```

#### Third-Party Services

- **MoMo Payment**: Integrated for Vietnamese payment processing
- **Google Sign-In**: For alternative authentication method

## 📚 API Documentation

### Authentication

- **POST** `/auth/login` - User login
- **POST** `/auth/register` - User registration
- **POST** `/auth/forgot-password` - Password recovery

### Services

- **GET** `/services` - List available services
- **GET** `/services/{id}` - Get service details

### Bookings

- **POST** `/bookings` - Create new booking
- **GET** `/bookings` - Get user bookings
- **PUT** `/bookings/{id}` - Update booking

### User Management

- **GET** `/user/profile` - Get user profile
- **PUT** `/user/profile` - Update user profile

## 🔧 Key Components

### Language Manager

The app supports multiple languages through a custom `LanguageManager`:

- Dynamic language switching
- Localized strings for all UI elements
- Support for English and Vietnamese

### Session Management

- Token-based authentication
- Automatic token refresh
- Secure session storage

### Payment Integration

- MoMo Payment SDK integration
- Secure payment processing
- Payment confirmation handling

## ⚠️ Limitations

### Current Scope

- **No offline services**: All operations require internet connectivity
- **Fixed reschedule windows**: Limited flexibility for booking changes
- **One employee per service**: Single provider assignment per booking
- **Predefined service areas**: Limited to supported locations

### Technical Constraints

- iOS 13.0+ minimum deployment target
- Requires active internet connection
- Dependent on third-party payment services
- Backend API availability required

## 👥 Contributors

**Team Five Little Monkeys**

- University capstone project team
- Full-stack development expertise
- Mobile and web development skills

## 📄 License

This project is developed for educational purposes as part of a university capstone project.

---

**Built with ❤️ by Team Five Little Monkeys**
