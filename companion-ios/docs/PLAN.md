# Companion: plan summary

The full plan is the Claude Doc "Kitchen & Life Companion — iOS Architecture and Design Plan" (https://claude.ai/artifact/DfLLGiV83ciRfr5XdALjgA). This page keeps the parts an implementer needs open next to the code. If the two disagree, the Doc wins; update this page.

## What it is
A personal iPhone app (iOS 26 and later, Mac later from shared code) for a household of two. It plans dinners, tracks macros, keeps perishables in the pantry up to date, writes the grocery list to Apple Reminders, turns appointment emails into calendar events with map locations, turns action requests from email and SMS into to-dos, and lets an AI agent work on to-dos you assign it. Siri handles common tasks and Claude provides the intelligence.

## Layers
Screens call features. Features use the pure domain core and reach outside services only through protocols. No server of its own: iCloud syncs, Claude reads, plans and acts.

| Layer | Depends on |
|---|---|
| Screens (SwiftUI) | Features, DesignSystem |
| Features (one package each) | Domain core, adapters through protocols |
| Domain core (pure Swift, no Apple frameworks) | nothing |
| Adapters (EventKit, MapKit, Gmail, Graph, Foundation Models, Keychain, Claude) | Domain core |

## Packages
`CompanionDomain`, `CompanionPersistence`, `CompanionDesignSystem`, `MealPlanningFeature`, `RecipesFeature`, `PantryFeature`, `ShoppingFeature`, `InboxFeature`, `RulesFeature`, `TodosFeature`, `AgentFeature`, `CompanionIntents`, `CompanionAdapters`, `CompanionIntelligence`, `CompanionWidgets`.

Added by this project (not in the Doc's package table):
- `CompanionTestSupport`: fakes, builders and test clocks (module FND3).
- `AssistantFeature`: the Ask sheet, router and question tools. The Doc describes the behaviour but names no package for it (modules AST0 to AST5).
- Protocols (ports) live in `CompanionDomain/Ports`, each added by the feature that first needs it.

## Rules that shape the work
- Amounts are stored in one base unit (g, ml, count); stock is the sum of a ledger of adjustments.
- Message text is never stored. Marketing and ignored senders never leave the phone.
- The agent never sends, submits, pays or accepts anything by itself.
- Liquid Glass only on the floating navigation layer; content sits on solid surfaces.
- Swift 6 strict concurrency, Swift Testing, `swift-format` (4 spaces, 120 columns).

## Points to settle with the Doc's author
- **Milestones section is empty.** The Doc's "Milestones and build order" has only its intro. The phases in `TASKS.md` follow its stated order (kitchen first, then Siri and to-dos, then accounts and Claude, then inbox, rules, agent) and can be changed in `tools/tasks/modules.py`.
- **Scenario I7** says the to-do goes "in Reminders"; the To-dos section says to-dos live in the app, mirrored to Reminders only if enabled. The module plan follows the To-dos section (INB10 creates a to-do; TDO3 is the optional mirror).
- **Gmail scope.** The Doc asks for read-only plus compose (for agent drafts). INB2 requests both at sign-in so consent is not asked again; draft saving ships in AGT5.
- **Scenario P5** expects a Reminders tick to reach the pantry "at the next refresh". KIT10 reads ticks when the app opens. No module schedules a background refresh for Reminders (INB11 covers mail only), so P5 is checked on app open unless one is added.
