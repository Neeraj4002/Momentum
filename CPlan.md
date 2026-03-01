# Student Skill Productivity App – Product Spec (MVP)

## 1. Problem Statement

Many students enter college with high expectations and ambitions but lack structure, clarity, and systems. Over time, this leads to procrastination, underutilization of college years, and regret after graduation.

This app aims to **convert long-term ambition into daily, actionable work** by guiding students from future goals down to what they should work on *today*.

This is **not** a motivation app or a surveillance productivity tool.  
It is a **self-accountability and planning system**.

---

## 2. Core Idea

**Big picture → Small execution**

- 5–10 year goals  
- ↓ compressed into  
- 1-year goals  
- ↓ broken into  
- Monthly focus  
- ↓ weekly focus  
- ↓ daily task  

Each day, the user:
- Knows exactly *what* to work on
- Knows *why* they are doing it
- Commits a realistic amount of time

---

## 3. App Name (Shortlist)

**Recommended**
- **Trajectory** – Direction over time, fits long-term planning
- **North** – Refers to a north star, clean and brandable

Other options:
- Blueprint
- Progression
- Forward

---

## 4. Killer Onboarding Flow (8 Screens Max)

### Screen 1: Reality Hook
**Message:**  
“Most students don’t fail — they drift.”

CTA:
- Create my plan
- Skip (optional)

---

### Screen 2: Time Horizon
**Question:**  
“How far ahead do you want to think?”

Options:
- 5 years
- 10 years
- Not sure (defaults to 5)

---

### Screen 3: Life Direction
**Question:**  
“In that time, what matters most to you?”

Multi-select chips:
- Career / Job
- Skills
- Money / Independence
- Health
- Side projects / Startup
- Higher studies

---

### Screen 4: Outcome Definition
For each selected area:

Prompt:  
“In 5 years, I want to be…”

- Single sentence
- Character-limited
- Helper examples shown

---

### Screen 5: 1-Year Compression
**Title:**  
“Let’s be realistic.”

Prompt:  
“If the next 12 months go well, where should you be?”

---

### Screen 6: Skill Focus
**Question:**  
“What skills matter most this year?”

- Max 3 selections
- Examples suggested

---

### Screen 7: Monthly Planning
Prompt:
“We’ll start simple. What’s your focus for the next 1–2 months?”

User selects or types:
- Month 1 focus
- Month 2 focus

(No full-year planning)

---

### Screen 8: Daily Commitment
**Question:**  
“On a normal day, how much time can you realistically give?”

Options:
- 15 min
- 30 min
- 60 min
- 90 min+

---

### Final Screen: Plan Summary
Show:
- Long-term goal
- 1-year goal
- Current monthly focus
- Daily time commitment

CTA:
**Start Day 1**

---

## 5. Daily Task System

### Where do daily tasks come from?

Tasks are derived from **weekly goals**, not auto-generated from nothing.

#### Weekly Setup (Hybrid Model)
User writes:
> “This week I want to work on: ______”

Then:
- App asks: “How many days will you work on this?”
- App auto-creates daily tasks:
  - “Work on [weekly goal]” for each day

Users can rename tasks if they want.

---

### Daily Screen (Single Focus)

Each day shows:
1. Today’s task (only one)
2. Time commitment
3. “Why” reminder (from onboarding)
4. Start button

No task lists. No clutter.

---

## 6. Time Tracking (Reality-Based)

### Built-in Timer (Primary)
- User taps **Start**
- Timer runs
- User taps **Done** or **Stop**
- Partial completion allowed

Purpose:
- Build ritual
- Capture intent, not perfection

---

### Manual Daily Check-in (Backup)
End-of-day prompt:
“Did you work on your goal today?”

Options:
- Yes
- A little
- No

Used when timer is skipped.

---

### Explicitly NOT Included
- Screen monitoring
- App usage tracking
- Website blocking
- Invasive tracking

The app is for **self-accountability**, not surveillance.

---

## 7. MVP Feature List

### Must-Have (MVP Only)
- Onboarding flow
- Goal hierarchy:
  - Long-term
  - 1-year
  - Monthly
  - Weekly
- Daily task view
- Built-in timer
- Manual daily check-in
- Streaks / simple progress indicator
- One daily notification

---

### Cut for MVP
- Social features
- Community
- AI coaching
- Advanced analytics
- Gamification beyond streaks
- Auto skill detection

---

## 8. Tech Stack (Rational Choice)

### Frontend
- **Flutter**
- State management: Riverpod or Bloc
- Local storage for speed

### Backend
- **Python + FastAPI**
- Responsibilities:
  - Auth
  - Goals
  - Tasks
  - Progress
  - Notifications logic

### Database
- PostgreSQL (safe default)
- Firebase acceptable for faster MVP

### Notifications
- Firebase Cloud Messaging
- Template-based messages
- No AI generation in v1

---

## 9. Validation Plan (Before & After Building)

### Step 1: Problem Validation
Talk to 10–15 students.

Ask:
1. “Do you feel you’re using college time well?”
2. “Do you have a written 1-year plan?”
3. “What stops you from working consistently?”

If pain is weak → stop.

---

### Step 2: Fake MVP
- Use Notion, Docs, or Figma
- Walk users through onboarding manually
- Ask:
  - “Would you use this daily?”
  - “What feels unnecessary or annoying?”

---

### Step 3: MVP Success Metric
Not downloads.

**Success = 7-day retention**

If users return for a week, the idea has potential.

---

## 10. Design Philosophy (Non-Negotiable)

- The app decides **what to focus on**
- The user decides **how well they do it**
- Small wins > motivation
- Consistency > intensity
- No guilt, no shaming

---

## 11. Honest Constraints

- The app cannot guarantee productivity
- It helps **disciplined but directionless students**
- Fails if it becomes motivational noise

---

## 12. Summary

This app is a **planning + execution bridge**, not a hype tool.

If built minimal, honest, and student-first, it is worth validating and shipping.


Short answer: **No — one focus at a time, not one task for a year.**
But your confusion is valid, so let’s clear it *cleanly*.

---

## The real model (important distinction)

### ❌ Not this

* One single task
* Repeated every day
* For a whole year

That would be boring, unrealistic, and wrong.

---

### ✅ This instead (hierarchical focus)

Think in **levels**, not “one task forever”.

### 1️⃣ Year = **Theme / Direction**

Example:

* “Become employable as a backend developer”
* “Build strong fundamentals + projects”

This **does not change daily**.

---

### 2️⃣ Month = **Concrete Outcome**

Example:

* Month 1: Authentication + user management
* Month 2: Core APIs + database design
* Month 3: Deployment + testing

Monthly focus changes.

---

### 3️⃣ Week = **Specific Goal**

Example:

* Week 1: Design schema + auth flow
* Week 2: Implement login/signup
* Week 3: JWT + role-based access

Weekly focus changes.

---

### 4️⃣ Day = **Single actionable task**

Example:

* “Design user schema”
* “Implement login endpoint”
* “Write unit tests for auth”

Daily task changes **every day**.

---

## Why “one task per day” matters

This is deliberate.

Students fail because:

* Too many tasks
* Too many choices
* No clear “what should I do *now*?”

By enforcing:

> **One task → One timer → One win**

You reduce:

* Decision fatigue
* Overwhelm
* Avoidance

---

## What happens when the task is done early?

Two options (both acceptable):

### Option A (default, MVP-safe)

* Task marked “Done”
* App says: “Good work. Stop here.”

This protects consistency.

---

### Option B (optional)

* “Add another task for today”
* User *opts in* to do more

Key: **Never auto-add more work.**

---

## What if the task is too big?

That’s a planning issue, not execution.

Fix at the **weekly level**:

* Weekly goals must be small enough to split into daily chunks

The app should gently enforce this:

> “This week’s goal looks big. Want to split it?”

---

## Visual mental model (simple)

```
Year:   Direction (stable)
Month:  Outcome (changes monthly)
Week:   Goal (changes weekly)
Day:    One task (changes daily)
```

---

## Why this matters for your app’s identity

Your app is not:

* A todo list
* A task manager
* A hustle tracker

It is:

> **A focus system that always answers:
> “What is the single best thing I should work on today?”**

---

## Final straight answer

* ❌ Not one task for a year
* ✅ One **focus at a time**, broken down properly
* ✅ One **daily task**, derived from weekly goals
* ✅ Multiple tasks over the year, but never at once

