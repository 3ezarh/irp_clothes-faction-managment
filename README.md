# 👔 irp_clothes

A fully customizable faction clothing management system for FiveM servers.

Designed for ESX-based communities that need complete control over faction uniforms, divisions, grades, and outfit management directly in-game.

---

## ✨ Features

* 🎖️ Grade-based outfit system
* 🏢 Division support
* 👮 Police, EMS, Sheriff, Mechanic, Taxi, Weazel and custom jobs
* ⚡ Live outfit updates without restarting resources
* 🎨 Male & Female outfit support
* 🔧 Fully configurable jobs, grades and permissions
* 🗑️ Outfit management and removal system
* 📦 Inventory integration support
* 🛠️ Easy developer integration
* 🚀 Optimized and lightweight

---

## 📸 Overview

`irp_clothes` allows faction managers to create, edit and organize uniforms directly in-game.

Every outfit can be assigned to:

* Job
* Grade
* Division
* Gender
* Custom Label

This allows servers to build complex faction structures without modifying code every time a new uniform is added.

---

## 🔥 Supported Jobs

Everything is configurable.

Example:

```lua
Config.AllowedJobs = {
    ['police'] = true,
    ['ambulance'] = true,
    ['sheriff'] = true,
    ['mecano'] = true,
    ['mecano2'] = true,
    ['weazel'] = true,
    ['taxi'] = true,
}
```

Add or remove any ESX job with a single configuration change.

---

## 🎖️ Division System

Supports custom divisions for every faction.

Example:

```lua
Config.Divisions = {
    ['police'] = {
        ['swat'] = 'SWAT',
        ['db'] = 'Detective Bureau',
        ['te'] = 'Traffic Enforcement',
        ['fa'] = 'Fire Arms',
    }
}
```

Perfect for large roleplay communities.

---

## 🏆 Grade Management

Each faction can define its own management rank.

Example:

```lua
Config.ManageGrades = {
    ['police'] = 13,
    ['ambulance'] = 7,
    ['sheriff'] = 13,
}
```

Only authorized members can create, edit or manage faction uniforms.

---

## ⚙️ Commands

### Set Outfit

```bash
/setcloth
```

Opens the outfit creation interface.

Manual usage:

```bash
/setcloth [grade] [label] [division]
```

Example:

```bash
/setcloth 5 Patrol swat
```

---

### Manage Outfits

```bash
/factioncloth
```

Opens the faction outfit management menu.

Optional gender filter:

```bash
/factioncloth male
/factioncloth female
```

---

### Testing Command

```bash
/checkmenu police
```

Opens a specific faction menu.

---

## 🧩 Developer Integration

You can open any faction menu from your own resources.

```lua
TriggerEvent('irp_clothes:openMenu', 'police')
```

Examples:

```lua
TriggerEvent('irp_clothes:openMenu', 'ambulance')

TriggerEvent('irp_clothes:openMenu', 'sheriff')

TriggerEvent('irp_clothes:openMenu', 'mecano')
```

This makes the system easy to integrate with NPCs, target systems, radial menus, tablets and custom UIs.

---

## 🎨 Customization

Everything is configurable:

* Jobs
* Grades
* Divisions
* Labels
* Icons
* Permissions
* Inventory Triggers

No code editing required.

Simply update the configuration file.

---

## 📦 Dependencies

Required:

* es_extended OR essentialmode
* ox_lib

---

## 🚀 Installation

1. Download the resource
2. Place it inside your resources folder
3. Configure jobs and permissions
4. Ensure the resource

```cfg
ensure ox_lib
ensure irp_clothes
```

---

## ❤️ Designed For Roleplay Servers

Whether you run a small community or a large serious RP server, `irp_clothes` provides a flexible and scalable faction uniform solution.

---

## 📄 License

MIT License

Feel free to use, modify and contribute.
