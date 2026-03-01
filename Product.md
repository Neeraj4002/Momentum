# Trajectory - Student Goal Achievement App
## Product Specification

### 🎯 Product Vision
Trajectory bridges the gap between student ambition and daily execution by converting long-term goals into focused daily work.

**Core Problem**: Students start college with high expectations but lack structure, leading to procrastination and regret after graduation.

**Solution**: A self-accountability system that breaks down 5-10 year goals into single daily tasks.

---

## 📱 Product Identity

**App Name**: Trajectory  
**Tagline**: "Direction over time"  
**Category**: Student Productivity / Goal Planning

**What Trajectory IS:**
- Self-accountability and planning system
- Focus system for directionless but disciplined students
- Planning + execution bridge

**What Trajectory is NOT:**
- Motivation app or surveillance tool
- Complex task manager
- Gamified productivity tracker

---

## 🎯 Core Value Proposition

> **"Always answers: What is the single best thing I should work on today?"**

### Hierarchy System
```
Year:   Direction (stable theme)
Month:  Concrete outcomes (changes monthly)
Week:   Specific goals (changes weekly)  
Day:    One actionable task (changes daily)
```

### User Benefits
- **Clarity**: No decision fatigue about what to work on
- **Progress**: Consistent daily wins build momentum
- **Direction**: Long-term vision guides daily choices
- **Reality**: Realistic time commitments prevent burnout

---

## 🛠️ Core Features (MVP)

### 1. Onboarding Flow (8 Screens)
1. **Reality Hook**: "Most students don't fail — they drift"
2. **Time Horizon**: Choose 5 or 10 year planning
3. **Life Direction**: Select focus areas (career, skills, health, etc.)
4. **Outcome Definition**: "In 5 years, I want to be..."
5. **1-Year Compression**: Realistic 12-month goals
6. **Skill Focus**: Max 3 key skills for the year
7. **Monthly Planning**: Next 1-2 months focus areas
8. **Daily Commitment**: Realistic daily time (15-90+ minutes)

### 2. Goal Hierarchy Management
- **Long-term Goals**: 5-10 year vision statements
- **Annual Goals**: Yearly objectives derived from long-term vision
- **Monthly Focus**: 1-2 specific outcomes per month
- **Weekly Goals**: Concrete weekly objectives
- **Daily Tasks**: Single actionable task per day

### 3. Daily Experience
- **Single Focus**: One task displayed per day
- **Context**: Why this task matters (connection to bigger goal)
- **Time Commitment**: Predetermined realistic duration
- **Simple Interface**: Task + Timer + Start button only

### 4. Time Tracking
- **Built-in Timer**: Pomodoro-style focus sessions
- **Flexible Completion**: Full or partial time allowed
- **Manual Backup**: End-of-day check-in if timer skipped
- **No Surveillance**: No screen monitoring or app tracking

### 5. Progress & Accountability
- **Daily Check-ins**: Simple "Did you work on your goal?" prompt
- **Streak Tracking**: Visual progress indicator
- **Weekly Review**: Progress assessment and next week planning
- **Monthly Adjustment**: Update focus based on progress

### 6. Notifications
- **Single Daily Reminder**: One notification per day
- **Template-based**: Simple, non-invasive messages
- **User-controlled**: Full notification settings control

---

## 🎨 User Experience Flows

### Daily Flow
1. **Morning**: Open app → See today's single task
2. **Work Session**: Start timer → Focus on task → Complete
3. **Evening**: Quick check-in → Mark progress
4. **Preparation**: Preview tomorrow's task

### Weekly Flow
1. **Sunday Planning**: Review previous week's progress
2. **Goal Setting**: Define next week's focus
3. **Task Generation**: App creates daily tasks from weekly goal
4. **Customization**: User can rename or adjust tasks

### Monthly Flow
1. **Progress Review**: Assess monthly milestone progress
2. **Focus Adjustment**: Update next month's priorities
3. **Goal Refinement**: Modify annual goals if needed

---

## 🔧 Technical Requirements

### Frontend
- **Platform**: Flutter (cross-platform mobile)
- **State Management**: Riverpod or Bloc
- **Local Storage**: SQLite for offline-first experience
- **UI/UX**: Minimal, clean, single-focus interface

### Backend
- **Framework**: Python + FastAPI
- **Database**: PostgreSQL (or Firebase for faster MVP)
- **Authentication**: Simple email/password or social login
- **Notifications**: Firebase Cloud Messaging

### Key Technical Decisions
- **Offline-first**: App works without internet connection
- **Simple sync**: Basic cloud backup for goal data
- **No AI**: Template-based suggestions only for MVP
- **Fast loading**: Local storage ensures instant app startup

---

## 📊 Success Metrics

### Primary Success Metric
**7-Day Retention Rate**: Users who return after one week

### Supporting Metrics
- Daily task completion rate (target: 60%+)
- Weekly planning completion (target: 70%+)
- Average session duration (target: 15+ minutes)
- Monthly goal adjustment rate (indicates engagement)

### Failure Indicators
- Less than 20% 7-day retention
- Average session under 5 minutes
- High task skipping rate (>50%)
- Notification opt-out rate >80%

---

## 🚀 Validation Plan

### Phase 1: Problem Validation
**Interview 10-15 students:**
1. "Do you feel you're using college time well?"
2. "Do you have a written 1-year plan?"
3. "What stops you from working consistently?"

**Success Criteria**: 80%+ express clear pain with current planning

### Phase 2: Solution Validation
**Create Fake MVP:**
- Use Notion/Figma to simulate app experience
- Walk 5 students through complete onboarding
- Test daily task system for 1 week

**Success Criteria**: 60%+ say "I would use this daily"

### Phase 3: MVP Validation
**Build and Test:**
- Launch with 20-30 beta users
- Track 7-day retention religiously
- Iterate based on user behavior

**Success Criteria**: 30%+ 7-day retention rate

---

## ⚠️ Risk Assessment

### High Risk
- **User Burnout**: Daily tasks feel overwhelming
- **Motivation Dependency**: App becomes motivational noise
- **Planning Paralysis**: Onboarding too complex

### Medium Risk
- **Goal Overwhelm**: Hierarchy system confuses users
- **Timer Resistance**: Students avoid time tracking
- **Retention Drop**: Initial enthusiasm fades quickly

### Low Risk
- **Technical Complexity**: Flutter + FastAPI is proven
- **Market Competition**: No direct competitor in this niche
- **Monetization**: Clear path to premium features

---

## 🔮 Future Vision (Post-MVP)

### Version 2.0
- **Goal Buddy System**: Peer accountability partnerships
- **Smart Suggestions**: AI-powered task recommendations
- **Campus Integration**: Connect with university resources

### Version 3.0
- **Alumni Network**: Connect with graduates in similar fields
- **Advanced Analytics**: Productivity pattern insights
- **Team Goals**: Collaborative project tracking

### Long-term Vision
- **Career Guidance**: Skills gap analysis and recommendations
- **Industry Integration**: Connect goals with internship opportunities
- **Success Stories**: Platform for sharing achievement journeys

---

## 💡 Design Principles

1. **Single Focus**: One task at a time, always
2. **User Agency**: App suggests, user decides
3. **Realistic Expectations**: Small wins over big promises
4. **No Guilt**: Progress tracking without shaming
5. **Future Connection**: Daily work tied to long-term vision

---

*Next Steps: Begin validation interviews with target students before any development.*