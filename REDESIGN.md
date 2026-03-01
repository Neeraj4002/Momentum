# Trajectory Complete Redesign Specification
## "Direction Over Time" - A Calm Technology Approach

---

## 🎯 DESIGN PHILOSOPHY SHIFT

### From "Comic Pop" to "Thoughtful Clarity"

The current "Comic Pop" style, while playful, contradicts Trajectory's core mission: **reducing cognitive load for overwhelmed students**. A comic-style interface creates visual noise when students need visual calm.

**New Design Philosophy**: Calm Technology meets Intentional Minimalism

| Current State | New Direction |
|---------------|---------------|
| Loud, playful colors | Calm, purposeful palette |
| Thick black borders | Subtle depth through shadows |
| Comic-style energy | Mentor-like warmth |
| Visual complexity | Breathing room |
| Stimulation | Focus |

---

## 🧠 PRODUCT DESIGN PRINCIPLES

### Core Experience Promise
> "A student opens Trajectory, feels a moment of calm clarity, knows exactly what to do, does it, and closes the app feeling accomplished."

### The Four Pillars

#### 1. **Calm Technology**
- The interface should feel like a quiet mentor, not a screaming notification
- Visual hierarchy through subtle contrast, not loud colors
- Anticipate needs rather than overwhelming with options

#### 2. **One Thing at a Time**
- Every screen answers ONE question
- Home: "What should I work on today?"
- Timer: "Am I focused right now?"
- Progress: "Am I on track?"

#### 3. **Future Self Connection**
- Every action connects to the bigger picture
- Visual metaphor: "Building blocks" toward future goals
- Today's work = Tomorrow's results

#### 4. **Respectful Design**
- No dark patterns or engagement manipulation
- Honest progress visualization
- Easy escape hatches everywhere

---

##  NEW COLOR SYSTEM

### Philosophy: "Thoughtful Depth"
Colors should guide attention, create hierarchy, and evoke calm confidence.

### Light Mode Palette

```dart
// Primary Palette
static const deepNavy = Color(0xFF1E3A5F);      // Trust, depth, intelligence
static const warmIndigo = Color(0xFF4F46E5);    // Primary actions, creativity
static const softTeal = Color(0xFF14B8A6);      // Success, growth, progress
static const warmAmber = Color(0xFFF59E0B);     // Gentle attention, warmth
static const forestGreen = Color(0xFF059669);   // Achievement, completion
static const softCoral = Color(0xFFF87171);     // Gentle alerts (rare)

// Background Hierarchy
static const primaryBg = Color(0xFFFAFBFC);     // Warm off-white (not clinical)
static const secondaryBg = Color(0xFFF3F4F6);   // Subtle depth for cards
static const tertiaryBg = Color(0xFFE5E7EB);    // Borders, dividers

// Text Hierarchy  
static const primaryText = Color(0xFF111827);   // Rich black
static const secondaryText = Color(0xFF4B5563); // Muted explanations
static const tertiaryText = Color(0xFF9CA3AF);  // Hints, timestamps
```

### Dark Mode Palette (Evening Study Mode)

```dart
// Surfaces - Rich navy-blacks for depth
static const darkBase = Color(0xFF0F172A);      // Primary background
static const darkSurface1 = Color(0xFF1E293B);  // Elevated cards
static const darkSurface2 = Color(0xFF334155);  // Interactive elements
static const darkSurface3 = Color(0xFF475569);  // Hover states

// Text on Dark
static const darkPrimaryText = Color(0xDEFFFFFF);   // 87% white
static const darkSecondaryText = Color(0x99FFFFFF); // 60% white
static const darkTertiaryText = Color(0x61FFFFFF);  // 38% white
```

### Color Ratio Rule (60-30-10)
- **60% Neutrals**: Backgrounds and large surfaces
- **30% Brand Colors**: Secondary elements, cards
- **10% Accents**: CTAs, highlights, progress indicators

---

## ✍️ NEW TYPOGRAPHY SYSTEM

### Font Selection: Inter (Primary)
- Designed for screens with excellent readability
- Extensive weight range for clear hierarchy
- Professional yet warm

### Alternative: Manrope (Display Text)
- For emotional moments (onboarding heroes, achievements)
- Warm, modern, approachable

### Type Scale (Golden Ratio Based)

```dart
class AppTypography {
  // Display - For hero moments, onboarding
  static const display1 = TextStyle(
    fontSize: 48,      // 3rem
    fontWeight: FontWeight.w600,
    letterSpacing: -1.5,
    height: 1.1,
  );
  
  static const display2 = TextStyle(
    fontSize: 36,      // 2.25rem
    fontWeight: FontWeight.w600,
    letterSpacing: -1.0,
    height: 1.2,
  );
  
  // Headings
  static const h1 = TextStyle(
    fontSize: 30,      // 1.875rem - Page titles
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  static const h2 = TextStyle(
    fontSize: 24,      // 1.5rem - Section headers
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.25,
  );
  
  static const h3 = TextStyle(
    fontSize: 20,      // 1.25rem - Card headers
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.3,
  );
  
  // Body
  static const bodyLarge = TextStyle(
    fontSize: 18,      // 1.125rem - Emphasized
    fontWeight: FontWeight.w400,
    height: 1.6,
  );
  
  static const body = TextStyle(
    fontSize: 16,      // 1rem - Default
    fontWeight: FontWeight.w400,
    height: 1.6,
  );
  
  static const bodySmall = TextStyle(
    fontSize: 14,      // 0.875rem - Secondary
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  
  // UI Elements
  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );
  
  static const caption = TextStyle(
    fontSize: 12,      // 0.75rem - Timestamps, hints
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );
  
  static const overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    textBaseline: TextBaseline.alphabetic,
  );
}
```

---

## 📐 SPACING SYSTEM

### 8px Base Grid

```dart
class AppSpacing {
  static const xs = 4.0;    // Micro adjustments
  static const sm = 8.0;    // Related elements
  static const md = 12.0;   // Button padding
  static const base = 16.0; // Default card padding
  static const lg = 24.0;   // Section spacing
  static const xl = 32.0;   // Component groups
  static const xxl = 48.0;  // Page sections
  static const xxxl = 64.0; // Major divisions
  static const hero = 96.0; // Hero spacing
}
```

### Touch Target Standards
- Minimum touch target: **44x44dp** (iOS) / **48x48dp** (Android)
- Button padding: `vertical: 14dp, horizontal: 24dp`
- Card padding: `20-24dp` all sides

---

## 🧩 COMPONENT DESIGN SYSTEM

### 1. Cards

#### Primary Card (Default)
```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x0F000000),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
  ),
  padding: EdgeInsets.all(20),
)
```

#### Elevated Card (Hero/Featured)
```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Colors.white, Color(0xFFF8FAFF)],
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Color(0x1A4F46E5), width: 1),
    boxShadow: [
      BoxShadow(
        color: Color(0x0D000000),
        blurRadius: 6,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 15,
        offset: Offset(0, 10),
      ),
    ],
  ),
)
```

### 2. Buttons

#### Primary Button (Main CTA)
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Color(0xFF4F46E5),
    foregroundColor: Colors.white,
    elevation: 0,
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    shadowColor: Color(0x4D4F46E5),
  ),
)
```

#### Secondary Button
```dart
OutlinedButton(
  style: OutlinedButton.styleFrom(
    foregroundColor: Color(0xFF374151),
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    side: BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
)
```

#### Ghost Button
```dart
TextButton(
  style: TextButton.styleFrom(
    foregroundColor: Color(0xFF4F46E5),
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
)
```

### 3. Input Fields

```dart
InputDecoration(
  filled: true,
  fillColor: Colors.white,
  contentPadding: EdgeInsets.all(16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Color(0xFF4F46E5), width: 1.5),
  ),
)
```

### 4. Progress Indicators

#### Linear Progress (Goal Progress)
```dart
ClipRRect(
  borderRadius: BorderRadius.circular(999),
  child: LinearProgressIndicator(
    value: progress,
    minHeight: 8,
    backgroundColor: Color(0xFFE5E7EB),
    valueColor: AlwaysStoppedAnimation<Color>(
      // Gradient effect via shader
      Color(0xFF4F46E5),
    ),
  ),
)
```

#### Circular Progress (Daily Completion)
```dart
CustomPaint(
  painter: CircularProgressPainter(
    progress: value,
    trackColor: Color(0xFFE5E7EB),
    progressColor: Color(0xFF059669),
    strokeWidth: 10,
  ),
  size: Size(140, 140),
)
```

---

## 📱 SCREEN REDESIGNS

### 1. SPLASH SCREEN

**Purpose**: First impression, brand establishment

**Design**:
- Clean white/off-white background
- Centered Trajectory logo (simple, elegant mark)
- Subtle gradient orb animation behind logo
- Tagline fades in: "Direction over time"
- No progress indicator (perceived speed over actual)

### 2. ONBOARDING FLOW (8 Screens)

**Philosophy**: A conversation, not a form. Each screen is a meaningful question from a wise mentor.

#### Screen Structure Template:
```
┌────────────────────────────┐
│  Progress (subtle dots)    │  ← top, minimal
├────────────────────────────┤
│                            │
│   [Visual/Illustration]    │  ← 30-35% of screen
│                            │
├────────────────────────────┤
│                            │
│   "Question Statement"     │  ← Large, emotional
│   (supporting context)     │  ← Secondary, optional
│                            │
├────────────────────────────┤
│                            │
│   [Input Area]             │  ← Generous touch targets
│                            │
├────────────────────────────┤
│   [Continue]    [Skip]     │  ← Clear but not dominant
└────────────────────────────┘
```

#### Screen 1: Reality Hook
- **Visual**: Abstract illustration of a path splitting
- **Statement**: "Most students don't fail—they drift."
- **Subtext**: "Trajectory helps you build intentional direction."
- **Action**: Single "Let's begin" button

#### Screen 2: Time Horizon
- **Statement**: "How far ahead do you want to see?"
- **Options**: Two elegant cards
  - "5 Years" - "For focused, immediate growth"
  - "10 Years" - "For long-term vision builders"
- **Design**: Cards with subtle hover/selection states

#### Screen 3: Life Direction
- **Statement**: "What matters most to you?"
- **Options**: Beautiful selectable chips (max 3)
  - Career & Skills
  - Health & Wellness
  - Relationships
  - Financial Growth
  - Creative Expression
  - Academic Excellence
- **Design**: Chips animate when selected with gentle bounce

#### Screen 4: Vision Statement
- **Statement**: "Complete this sentence..."
- **Prompt**: "In [5/10] years, I want to be..."
- **Input**: Large, comfortable text area
- **Hint**: "A software engineer leading a team..."
- **Design**: Writing feels contemplative, spacious

#### Screen 5: Year Compression
- **Statement**: "Let's make this year count."
- **Prompt**: "What ONE outcome would make this year successful?"
- **Input**: Single focused text field
- **Example chips**: "Land an internship", "Build 3 projects"

#### Screen 6: Skill Focus
- **Statement**: "Focus creates progress."
- **Prompt**: "Choose up to 3 skills to develop this year"
- **Options**: Searchable skill chips or custom input
- **Design**: Selected skills become prominent cards

#### Screen 7: Monthly Focus
- **Statement**: "This month's mission..."
- **Prompt**: "What would you like to accomplish in the next 30 days?"
- **Input**: 1-2 specific outcomes
- **Connection**: Shows link to yearly goal

#### Screen 8: Daily Commitment
- **Statement**: "How much time can you realistically give?"
- **Options**: Beautiful slider or segmented control
  - 15 min (Quick win)
  - 30 min (Solid progress)
  - 45 min (Deep work)
  - 60+ min (Maximum impact)
- **Closing**: "Your trajectory is set. Let's begin."

### 3. HOME SCREEN (Daily Focus)

**Purpose**: Answer "What should I work on today?" immediately and beautifully.

**Design Philosophy**: This is the sacred space. One focal point.

```
┌────────────────────────────────────────┐
│                                        │
│  Good morning, [Name] ☀️               │
│  [Contextual greeting based on time]   │
│                                        │
├────────────────────────────────────────┤
│                                        │
│  ┌────────────────────────────────┐   │
│  │                                │   │
│  │    TODAY'S FOCUS               │   │
│  │    ─────────────────           │   │
│  │                                │   │
│  │    "Write 500 words of your   │   │  ← THE TASK
│  │     portfolio project"         │   │     (Hero display)
│  │                                │   │
│  │    ⏱ ~30 minutes              │   │
│  │    🎯 Connected to: Portfolio │   │
│  │                                │   │
│  │    ┌──────────────────────┐   │   │
│  │    │    Start Focus        │   │   │  ← Primary CTA
│  │    └──────────────────────┘   │   │
│  │                                │   │
│  │    Mark complete   •   Defer  │   │  ← Subtle alternatives
│  │                                │   │
│  └────────────────────────────────┘   │
│                                        │
├────────────────────────────────────────┤
│                                        │
│  Your Streak: 🔥 7 days               │
│  ════════════════════░░░░░            │
│  Building toward your future self      │
│                                        │
└────────────────────────────────────────┘
│  🏠 Home   │  📊 Progress  │  ⚙️ More │ ← Bottom nav
└────────────────────────────────────────┘
```

**Key Design Decisions**:
- Task card is elevated, commands attention
- Subtle gradient background, time-of-day adaptive
- Connection to goal is visible but unobtrusive
- Streak visualization uses "building blocks" metaphor
- Abundant white space creates calm

### 4. TIMER/FOCUS SCREEN

**Purpose**: During focus time, the app disappears. Gentle companion, not distraction.

```
┌────────────────────────────────────────┐
│                              ✕ End     │  ← Discrete exit
│                                        │
│                                        │
│                                        │
│           ┌──────────────┐            │
│           │              │            │
│           │    23:47     │            │  ← Large, peaceful
│           │   remaining  │            │
│           │              │            │
│           └──────────────┘            │
│                                        │
│     ═══════════════════════════════   │  ← Minimal progress
│                                        │
│                                        │
│        "Write 500 words..."           │  ← Tiny task reminder
│                                        │
│                                        │
│                                        │
│            ⏸ Pause                     │  ← Single action
│                                        │
└────────────────────────────────────────┘
```

**Design Decisions**:
- Dark/muted palette reduces eye strain
- No animations during focus (static peace)
- Timer typography is large but not aggressive
- Ambient mode option for screen dimming
- Haptic feedback on completion

### 5. PROGRESS SCREEN

**Philosophy**: Inspire, don't judge. Show growth, not failure.

```
┌────────────────────────────────────────┐
│  Your Progress                         │
│                                        │
├────────────────────────────────────────┤
│                                        │
│  This Week                             │
│  ┌────────────────────────────────┐   │
│  │  ●●●●●○○  5 of 7 days         │   │
│  │                                │   │
│  │  71% on track                  │   │
│  │  Great momentum!               │   │
│  └────────────────────────────────┘   │
│                                        │
│  Your Goals                            │
│  ┌────────────────────────────────┐   │
│  │  🎯 Portfolio Project          │   │
│  │     ════════════════░░░░ 65%  │   │
│  │     On track for March 15     │   │
│  └────────────────────────────────┘   │
│                                        │
│  ┌────────────────────────────────┐   │
│  │  📚 Learn React Native         │   │
│  │     ═══════════░░░░░░░░░ 40%  │   │
│  │     Slight adjustment needed   │   │
│  └────────────────────────────────┘   │
│                                        │
│  Building Your Future                  │
│  ┌────────────────────────────────┐   │
│  │                                │   │
│  │   [Visual: Brick-by-brick     │   │
│  │    representation of          │   │
│  │    progress over time]        │   │
│  │                                │   │
│  └────────────────────────────────┘   │
│                                        │
└────────────────────────────────────────┘
```

**Design Decisions**:
- Lead with wins (completed days, streaks)
- Contextualize gaps positively
- "Building blocks" visual metaphor
- Smooth curves in graphs, not harsh bars
- Green-forward color usage

### 6. GOALS MANAGEMENT

**Philosophy**: Progressive disclosure. Show overview, reveal details on demand.

```
┌────────────────────────────────────────┐
│  ← Back         Goals                  │
│                                        │
├────────────────────────────────────────┤
│                                        │
│  Your 5-Year Direction                 │
│  "Become a skilled software engineer   │
│   leading impactful projects"          │
│                                    ✏️  │
│                                        │
├────────────────────────────────────────┤
│                                        │
│  This Year's Focus                     │
│                                        │
│  ┌────────────────────────────────┐   │
│  │  Build Portfolio                │   │
│  │  ════════════════░░░ 70%       │   │
│  │                            >   │   │
│  └────────────────────────────────┘   │
│                                        │
│  ┌────────────────────────────────┐   │
│  │  Learn 3 Frameworks             │   │
│  │  ═══════════░░░░░░░ 45%        │   │
│  │                            >   │   │
│  └────────────────────────────────┘   │
│                                        │
│  ┌ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┐   │
│    + Add New Goal                     │
│  └ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┘   │
│                                        │
└────────────────────────────────────────┘
```

---

## 🎭 MICRO-INTERACTIONS

### Task Completion Celebration

```
Sequence (total ~800ms):
1. Checkbox fills with satisfying checkmark (150ms, ease-out)
2. Subtle pulse ripple from checkbox (200ms)
3. Card gently lifts with soft glow (150ms)
4. Gentle confetti particles (4-6 particles, 300ms)
5. Progress ring increments smoothly (400ms)
6. Card settles gracefully (200ms)
```

### Button Interactions

```
Hover: scale(1.02), shadow increases
Active: scale(0.98), shadow decreases
Focus: 3px ring in brand color with 15% opacity fill
```

### Page Transitions

```
Forward: New page slides from right (300ms, ease-out)
Back: Current page slides right, previous fades in (250ms)
Shared elements: Hero animation morphing (400ms)
```

### Loading States

```
- Skeleton screens with subtle shimmer (left-to-right)
- Never spinners (spinners create anxiety)
- Optimistic UI where possible
- Content fades in staggered (50ms intervals)
```

---

## 🌙 DARK MODE SPECIFICATION

### Philosophy
Not inverted light mode—a designed experience for evening studying.

### Implementation

```dart
// Surface hierarchy through brightness
static const darkSurfaces = {
  'base': Color(0xFF0F172A),     // Level 0
  'elevated1': Color(0xFF1E293B), // Level 1 (+8)
  'elevated2': Color(0xFF334155), // Level 2 (+8)
  'elevated3': Color(0xFF475569), // Level 3 (+8)
};

// Shadows become subtle glows
BoxShadow darkCardShadow = BoxShadow(
  color: Color(0x0DFFFFFF),
  blurRadius: 8,
  offset: Offset(0, 2),
);

// Accent colors slightly desaturated
static const darkIndigo = Color(0xFF6366F1);
static const darkTeal = Color(0xFF2DD4BF);
```

---

## ♿ ACCESSIBILITY CHECKLIST

### Visual
- [ ] All text meets WCAG AA contrast (4.5:1 minimum)
- [ ] Touch targets 44x44dp minimum
- [ ] Color is never the only indicator
- [ ] Supports system font scaling up to 200%

### Interaction
- [ ] Full screen reader support (semantic labels)
- [ ] Keyboard navigation functional
- [ ] Focus indicators visible and high contrast
- [ ] Respects `prefers-reduced-motion`

### Cognitive
- [ ] Clear, jargon-free language
- [ ] Predictable navigation patterns
- [ ] Confirmation for destructive actions
- [ ] Easy undo for mistakes

---

## 📊 DESIGN TOKENS (FLUTTER IMPLEMENTATION)

### Implementation File Structure

```
lib/core/theme/
├── app_theme.dart           # Main theme configuration
├── colors.dart              # Color definitions
├── typography.dart          # Text styles
├── spacing.dart             # Spacing constants
├── shadows.dart             # Shadow definitions
├── radius.dart              # Border radius constants
└── animations.dart          # Duration and curve definitions
```

---

## 🎯 PSYCHOLOGICAL DESIGN PATTERNS

### 1. Zeigarnik Effect (Progress Visibility)
- Show "in progress" goals prominently
- Never shame incomplete work—reframe as "continuing today"

### 2. Implementation Intentions
- App becomes the "when" in "when-then" plans
- "When I open Trajectory in the morning, I see exactly what to do"

### 3. Visual Progress Metaphor
- "Building blocks" toward future self
- Each completed day adds to visible structure
- Gaps are opportunities, not failures

### 4. Calm Over Stimulation
- Predictable rewards (not variable/addictive)
- Same encouragement for same achievement
- Consistent delight, not random surprises

---

## 🚀 IMPLEMENTATION PRIORITY

### Phase 1: Foundation (Week 1-2)
1. New theme system (colors, typography, spacing)
2. Core components (buttons, cards, inputs)
3. Update splash and home screens

### Phase 2: Experience (Week 3-4)
4. Redesigned onboarding flow
5. New timer/focus experience
6. Progress visualization

### Phase 3: Polish (Week 5-6)
7. Micro-interactions and animations
8. Dark mode implementation
9. Accessibility audit and fixes

---

## 📝 DESIGN REVIEW CHECKLIST

Before finalizing any screen:

- [ ] **Squint test**: Hierarchy visible when blurred?
- [ ] **One focal point**: Clear what to focus on?
- [ ] **Calm presence**: Does it feel peaceful or busy?
- [ ] **Typography**: Clear hierarchy, comfortable reading?
- [ ] **Touch targets**: All 44dp+ minimum?
- [ ] **Emotional tone**: Warm and supportive?
- [ ] **Accessibility**: Contrast, labels, keyboard nav?
- [ ] **Connection**: Does action link to bigger goal?

---

*This redesign transforms Trajectory from a playful comic-style app into a calm, intentional tool that respects students' mental state while guiding them toward their future selves.*
