# Notes

## Possible adaptive strategies

- Count enemies on doubler
  We can either:
  - Reinforce the doubler
  - Change focus to 3rd altar

## Main files

- [`t1.nss`](./CG2526-compatible_extracted/t1.nss): Default AI script.
- [`t5.nss`](./CG2526-compatible_extracted/t5.nss): Main AI script for our team.
- [`our_constants.nss`](./CG2526-compatible_extracted/our_constants.nss): Helper functions for us.

## Edit in VSCode

Link to toolset for extracting .mod files: [NWN Toolset](https://github.com/niv/neverwinter.nim)

NOTE: Change the default NWN folder, extract toolset in the NWN folder. Additionally there is a vscode lang server [NWN Language Server](https://marketplace.visualstudio.com/items?itemName=PhilippeChab.nwscript-ee-language-server)

### Extract .mod

To extract .mod files, use the following command in the powershell :

```powershell
# Go back to NWN folder
cd C:\Users\M\Desktop\NWN

# Create and enter extraction folder
mkdir CG2526_extracted
cd CG2526_extracted

# Extract (files come to current directory)
..\neverwinter-x86_64-windows\nwn_erf.exe -x -v -f ..\CG2526\CG2526.mod

# Done! Now open in VS Code
cd ..
```

### Repack to .mod

```powershell
# Go back to NWN folder
cd C:\Users\M\Desktop\NWN

# Create new .mod from extracted files
.\neverwinter-x86_64-windows\nwn_erf.exe -c -f CG2526_NEW.mod -e MOD CG2526_extracted
```

## AI Strategies

- [T1](#t1-ai)
- [T2–T15](#t2---t15-ai)

### T1 AI

**Purpose:**  
Simple out-of-combat movement and coordination script; combat uses the default NWN AI.

---

#### **Core Behavior**

- **On Spawn:**  
  Each creature picks a **random target** and starts moving toward it.

- **On Each Heartbeat (every 6s):**
  - If already **in combat**, do nothing.
  - Otherwise, check its current **target** (stored in `"TARGET"`).
  - If another **teammate** is already closer to that same target, idle, and not fighting → **choose a new target** to avoid crowding.
  - Otherwise, **run toward** the target’s current location.

---

**Effect:**  
The script ensures team members **spread out** across different targets instead of all chasing the same one, while **default NWN combat AI** handles fighting.

## T2 - T15 AI

**Purpose:**  
A family of **inactive or placeholder AI scripts**, used for testing, team separation, or non-combat NPCs.  
Each version (T2–T15) differs only in the **team name prefix** (e.g., `UNDEFINED-2-`, `UNDEFINED-3-`, … `UNDEFINED-15-`).

---

### **Core Behavior**

- **Combat (`T#_DetermineCombatRound`)**

  - Performs **no combat actions**.
  - NPCs do not attack, defend, or respond to enemies.

- **User-Defined Events (`T#_UserDefined`)**

  - Ignores all NWN AI events (heartbeat, spawn, perception, damage, etc.).
  - NPCs remain completely passive and non-reactive.

- **Initialization (`T#_Initialize`)**
  - Assigns a team name in the format:  
    `"UNDEFINED-#-" + lowercase(color)`
  - Used to label and group different inactive teams for organization or debugging.

---

**Effect:**  
Scripts **T2–T15** act as **non-interactive AI modules**, keeping NPCs stationary and unresponsive.  
They are typically used to represent **dummy actors, test entities, or passive teams** in controlled scenarios.
