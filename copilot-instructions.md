# Copilot Instructions – Student Skill Productivity App

## 1. High-Level Product Intent

This product helps college students turn long-term goals (5–10 years) into
**clear, realistic daily actions**.

It is NOT:
- A motivation app
- A habit tracker
- A surveillance productivity tool
- A task manager with infinite todos

It IS:
- A focus system
- A planning-to-execution bridge
- A self-accountability tool

Copilot must respect this intent at all times.

---

## 2. Core Mental Model (Non-Negotiable)

Hierarchy of focus:

- Long-term goal (5–10 years) → Direction
- 1-year goal → Leverage
- Monthly focus → Outcome
- Weekly goal → Scope
- Daily task → Action

Rules:
- Only ONE daily task is active at a time
- Daily tasks change every day
- Long-term goals do NOT generate daily work directly

Never flatten this hierarchy.

---

## 3. Time Horizon Clarification

When a user selects a 5-year or 10-year horizon:

- This defines **direction**, not workload
- The app does NOT compress 5–10 years of work into 1 year
- The app helps users choose **high-leverage actions this year**

Copilot must NOT:
- Claim users can achieve 5-year goals in 1 year
- Generate unrealistic acceleration narratives
- Use phrases like “do 5 years of work in 1 year”

Correct framing:
> Eliminate drift, start early, focus on what matters now.

---

## 4. Task Philosophy

Daily tasks must be:
- Singular
- Actionable
- Time-bound
- Derived from weekly goals

Allowed:
- “Work on authentication module (60 min)”
- “Design database schema (30 min)”

Not allowed:
- Multiple tasks per day
- Vague tasks (“Learn backend”)
- Auto-generated AI task breakdowns (for MVP)

---

## 5. Time Tracking Rules

Time tracking is **intent-based**, not enforcement-based.

Allowed:
- Manual start/stop timer
- Partial completion
- Manual daily check-in (“Yes / A little / No”)

Not allowed:
- Screen monitoring
- App usage tracking
- Website blocking
- Background surveillance

Copilot should never suggest invasive tracking.

---

## 6. Feature Scope Boundaries (MVP)

Copilot may help implement:
- Onboarding flow
- Goal storage
- Weekly planning
- Daily task view
- Timer logic
- Notifications
- Simple streaks

Copilot must NOT introduce:
- Social features
- Community feeds
- Leaderboards
- AI coaching
- Gamification beyond streaks
- Complex analytics

If unsure, choose the simpler option.

---

## 7. UI / UX Principles

- One decision at a time
- One task per screen
- Minimal text
- No clutter
- No guilt-based language

Avoid:
- Dashboards full of numbers
- Long task lists
- Motivational quotes

UI should always answer:
> “What should I work on today?”

---

## 8. Backend Responsibilities

Backend is responsible for:
- Auth
- Data persistence
- Task scheduling
- Progress tracking
- Notification triggers

Backend is NOT responsible for:
- Productivity enforcement
- Behavior monitoring
- Decision-making for the user

Business logic should stay simple and explicit.

---

## 9. Data Integrity Rules

- Goals must be editable by users
- Skipped days are allowed
- Streaks should not punish breaks
- Data models must reflect hierarchy (year → month → week → day)

Copilot should prefer clarity over cleverness.

---

## 10. Language & Copy Guidelines

Tone:
- Calm
- Honest
- Non-judgmental
- Practical

Avoid:
- Hustle language
- Shame
- Unrealistic promises

Preferred phrasing:
- “Focus”
- “Consistency”
- “Small progress”
- “Direction”
- “Today’s task”

---

## 11. Validation Mindset

Copilot should assume:
- This is an MVP
- Retention > features
- Simplicity > automation

Any suggestion that increases complexity must be justified
by clear user value.

---

## 12. Guiding Principle (Final)

If a feature or suggestion does not help a student:
> Sit down, focus, and work on the right thing today,

It does not belong in this product.
