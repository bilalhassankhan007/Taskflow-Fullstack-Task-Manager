# TaskFlow

## Flodo - Task Management App

A full-stack task management application built with **Flutter** on the frontend and **FastAPI + PostgreSQL** on the backend.  
The app supports task creation, editing, deletion, dependency handling through **Blocked By**, draft persistence, title search, status filtering, and a debounced search experience with highlighted matches.

---

# Table of Contents

- [1. Project Overview](#1-project-overview)
- [2. Project Objective](#2-project-objective)
- [3. Scope](#3-scope)
- [4. Track Chosen](#4-track-chosen)
- [5. Stretch Goal Chosen](#5-stretch-goal-chosen)
- [6. Core Features Implemented](#6-core-features-implemented)
- [7. Functional Requirements Coverage](#7-functional-requirements-coverage)
- [8. Tech Stack](#8-tech-stack)
- [9. Architecture Overview](#9-architecture-overview)
- [10. Folder Structure](#10-folder-structure)
- [11. Database Design](#11-database-design)
- [12. API Overview](#12-api-overview)
- [13. Application Flow](#13-application-flow)
- [14. Setup Instructions](#14-setup-instructions)
- [15. Running the Project](#15-running-the-project)
- [16. Testing](#16-testing)
- [17. Key Technical Decisions](#17-key-technical-decisions)
- [18. AI Usage Report](#18-ai-usage-report)
- [19. Future Improvements](#19-Conclusion)

---

# 1. Project Overview

TaskFlow is a task management application designed to provide a clean and practical workflow for managing dependent tasks.

Each task contains:

- **Title**
- **Description**
- **Due Date**
- **Status**
- **Blocked By** _(optional dependency on another task)_

The system visually distinguishes blocked tasks until their dependency is marked as **Done**, helping users understand task order and execution dependencies more clearly.

---

# 2. Project Objective

The objective of this project is to build a **functional, visually polished, and maintainable** task management application that demonstrates:

- clean full-stack architecture
- proper state management in Flutter
- REST API integration
- relational data modeling
- user-friendly task workflows
- production-style code structure
- draft persistence and responsive UX behavior

---

# 3. Scope

This project covers the required **Track A** implementation:

- Flutter frontend
- Python backend
- PostgreSQL database
- REST API integration between frontend and backend

The focus of this submission is a **complete and stable core application** rather than adding unnecessary extra features.

---

# 4. Track Chosen

**Track A - The Full-Stack Builder**

Implemented with:

- **Frontend:** Flutter & Dart
- **Backend:** FastAPI (Python)
- **Database:** PostgreSQL

---

# 5. Stretch Goal Chosen

**Debounced Autocomplete Search**

Implemented behavior:

- task list filtering based on typed title input
- debounced search calls
- matching text highlighted inside task titles

---

# 6. Core Features Implemented

## Task Data Model

Each task includes:

- Title
- Description
- Due Date
- Status (`To-Do`, `In Progress`, `Done`)
- Blocked By _(optional)_

## Main List View

- Displays all created tasks
- Shows due date and status
- Highlights blocked state visually
- Displays dependency information

## Task Creation and Edit

- Create new tasks
- Edit existing tasks
- Prefilled values in edit mode
- Validation for required fields

## CRUD Operations

- Create
- Read
- Update
- Delete

## Draft Persistence

- Unsaved task input is preserved when leaving the create screen
- Draft is restored when reopening the creation form
- Draft is cleared after successful task creation

## Search and Filter

- Search tasks by title
- Filter tasks by status
- Debounced search behavior
- Matching title text highlighting

## Required UX Delay Handling

- Simulated **2-second delay** on task creation and update
- UI remains responsive
- Clear loading state shown
- Save button disabled to prevent double submission

---

# 7. Functional Requirements Coverage

## Implemented

- [x] Main list view
- [x] Task creation
- [x] Task editing
- [x] CRUD operations
- [x] Draft persistence
- [x] Search by title
- [x] Filter by status
- [x] Blocked task visual distinction
- [x] Backend API integration
- [x] 2-second create/update delay with loading state
- [x] Double-submit prevention
- [x] Debounced search with highlighted results

---

# 8. Tech Stack

## Frontend

- Flutter
- Dart
- Riverpod
- Dio
- Shared Preferences
- Intl

## Backend

- FastAPI
- SQLAlchemy
- Psycopg
- Pydantic
- Python Dotenv

## Database

- PostgreSQL

## Testing

- Pytest
- FastAPI TestClient
- Manual API testing with Postman

---

# 9. Architecture Overview

## High-Level Architecture

Flutter App
|
| HTTP / REST
v
FastAPI Backend
|
v
PostgreSQL Database

---

### Backend Design

The backend follows a layered structure:

- **Routes** - API endpoints
- **Services** - business logic
- **Repositories** - database interaction
- **Models** - SQLAlchemy entities
- \*\*Schemas - request/response validation
- \*\*Frontend Design

The Flutter app follows a feature-based structure:

- **domain** - task entity and status mapping
- **data** - repository and draft persistence
- **presentation** - screens, widgets, and state controllers
- **core** - API config, Dio client, debouncer

---

10. # Folder Structure

    TaskFlow App
    ├── backend
    │ ├── app
    │ │ ├── api
    │ │ │ └── routes
    │ │ ├── core
    │ │ ├── models
    │ │ ├── repositories
    │ │ ├── schemas
    │ │ ├── services
    │ │ └── main.py
    │ ├── tests
    │ ├── requirements.txt
    │ ├── .env
    │ └── .gitignore
    │
    └── flutter_app
    ├── lib
    │ ├── app
    │ ├── core
    │ └── features
    │ └── tasks
    ├── android
    ├── ios
    ├── web
    ├── windows
    └── pubspec.yaml

11. # Database Design

- **Table:** tasks

**Key Columns**

- id
- title
- description
- due_date
- status
- blocked_by_task_id
- created_at
- updated_at

### Design Notes

- **blocked_by_task_id** is a self-reference to another task
- if a blocking task is deleted, the relation is safely cleared
- cyclic dependency validation is handled in backend business logic

12. # API Overview
    **Base URL** - http://127.0.0.1:8000

## Endpoints

### Health

- GET /health

### Tasks

- GET /api/v1/tasks
- GET /api/v1/tasks/{task_id}
- POST /api/v1/tasks
- PUT /api/v1/tasks/{task_id}
- DELETE /api/v1/tasks/{task_id}

## Supported Query Parameters

- search
- status_filter

# 13. Application Flow

## Create Task Flow

- User opens create screen
- Fills task details
- Draft is stored locally while typing
- User taps Save
- Loading state appears
- 2-second delay is simulated
- Task is created through API
- Draft is cleared
- Task list refreshes

## Edit Task Flow

- User taps an existing task
- Existing values are pre-filled
- User updates fields
- Save triggers loading state
- 2-second delay is simulated
- Task is updated through API
- Task list

## Blocked Task Flow

- Task B selects Task A in Blocked By
- Task B appears visually blocked while Task A is not **Done**
- Once Task A becomes **Done**, Task B becomes active

# 14. Setup Instructions

## Prerequisites

Make sure the following are installed:

- Flutter SDK
- Android Studio or Flutter-compatible emulator
- Python 3.12+
- PostgreSQL
- Git

# 15. Running the Project

## Backend Setup

### 1. Go to backend folder

**_cd "C:\BILAL\TaskFlow App\backend"_**

### 2. Activate virtual environment

**_.\.venv\Scripts\Activate.ps1_**

### 3. Install dependencies

**_pip install -r requirements.txt_**

### 4. Create PostgreSQL Database

Create a Database named:
\*\*\*taskflow_db

### 5. Configure .env

DATABASE_URL=postgresql+psycopg://postgres:YOURDBPASSWORD@localhost:5432/taskflow_db
APP_NAME=TaskFlow API
APP_HOST=127.0.0.1
APP_PORT=8000
ALLOWED_ORIGINS=\*

### 6. Run Backend

uvicorn app.main:app --reload

### 7. API docs

http://127.0.0.1:8000/docs

### Frontend Setup

**_1. Go to Flutter app folder_**
cd "C:\BILAL Important\TaskFlow App\flutter_app"

**_2. Get packages_**
flutter pub get

**_3. Check API base URL_**
For Windows desktop / Flutter web on same machine:
static const String baseUrl = 'http://127.0.0.1:8000';

**_4. Run Flutter app_**
flutter run

#16. Testing

## Manual Testing Completed

- Task creation
- Task editing
- Task deletion
- Search by title
- Filter by status
- Blocked task visual behavior
- Draft persistence behavior
- API integration flow

## Automated Testing

- Basic backend tests were added using pytest and FastAPI TestClient.

### Example tests

- test_health
- test_create_and_delete_task

**Run Tests:** -
pytest-v

# 19. AI Usage Report

- generating initial project scaffolding
- refining backend layering
- debugging PostgreSQL driver issues

# 20. Conclusion

TaskFlow successfully implements the required Track A full-stack task management experience using Flutter, FastAPI, and PostgreSQL.

**The project focuses on:**

- stable core functionality
- clean architecture
- user-friendly task workflows
- dependency-aware UI behavior
- maintainable code organization
