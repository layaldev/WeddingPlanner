# Wedding Planner

CSCI410 – Project 1. A Flutter app to enter wedding details, pick expenses and see the remaining budget. No database: all data is kept in memory and passed between pages.

Authors: Hussein Hraibi (12333179), Layal Abdul Khalek (62330128)

## Pages
1. **Home** – welcome, *Start Planning*, *View Wedding Summary*
2. **Wedding Details** – names, date picker, guests, location dropdown, style radio buttons
3. **Budget Planner** – total budget, "Include this expense?" checkboxes, editable amounts, over-budget warning
4. **Final Summary** – all details + `Remaining = Budget − Included expenses`

## Run
```
flutter create .
flutter pub get
flutter run
```
