<p align="center">
  <img src="assets/icons/PulseAI_Icon_256x256.png" alt="PulseAI Logo" width="128"/>
</p>

<h1 align="center">PulseAI</h1>

<p align="center">
  Deterministic AI-native runtime system
</p>

---

## Overview

PulseAI is a **deterministic execution system** designed for:

- Strict architectural separation
- Fail-fast execution
- Predictable module loading
- AI-driven orchestration (runtime layer)

> PulseAI is not a collection of scripts — it is a **structured runtime platform**.

---

## Core Architecture

```text
Bootstrap → Runtime → Core → State → Shell
```

| Layer     | Responsibility |
|----------|----------------|
| Bootstrap | Initialization (no logic) |
| Runtime   | Orchestration |
| Core      | Deterministic primitives |
| State     | Persistence |
| Shell     | UI / interaction |

---

## Key Principles

- Deterministic behavior  
- No implicit discovery  
- Fail-fast (no silent errors)  
- Strict module boundaries  
- Explicit data flow  

---

## Installation

PulseAI is installed using the official installer:

https://github.com/it-supporter/PulseAI-Installer

The installer will:

- Clone this repository  
- Install it locally  
- Initialize the system  

### Default installation path

```text
$HOME\PulseAI.INSTALLED
```

---

## Runtime Context

After installation:

- This repository becomes your **local PulseAI system**  
- It is executed via `Start-PulseAI.ps1`  
- Runtime state is stored in `.pulseai/` (not version-controlled)  

---

## Quick Start

```powershell
cd $HOME\PulseAI.INSTALLED
.\Start-PulseAI.ps1
```

---

## Repository Structure

```text
PulseAI
├── Start-PulseAI.ps1
├── Modules/
│   ├── PulseAI-Bootstrap
│   ├── PulseAI-Core
│   └── (future modules)
├── assets/
└── .gitignore
```

---

## Important Notes

### `.pulseai` folder

This folder is:

- Machine-specific state  
- Created at runtime  
- NOT part of the repository  

---

## Current Status

- Bootstrap system implemented  
- Deterministic module loading  
- Installer integration ready  

Next:

- Runtime orchestration  

---

## License

Apache License 2.0  
See `LICENSE` file for details.

---

## Author

Henrik Burchardt  
Reservehjernen
