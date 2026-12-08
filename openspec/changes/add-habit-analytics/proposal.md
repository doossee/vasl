## Why
Habit history and life-area statistics need a shared offline backend contract before #35–#39 can implement their screens.

## What Changes
- Read habit history and consistency from recurring planner activities.
- Store and correct recurring occurrence completion by stable key.
- Compare completed planner activity across equal calendar periods.

## Impact
- Backend: #91, first a contract PR, then the local implementation.
- Frontend: #35–#39 consume the contract.
- Depends on #75 and #76. The founder approved the calculation rules for #91.