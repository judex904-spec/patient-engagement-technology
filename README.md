Patient Engagement Technology Smart Contract

A Clarity smart contract designed to represent a simple patient engagement back end for reminders, health education, adherence tracking, and satisfaction surveys.

Features:
- Registers patients with core contact information and a preferred communication channel (SMS, email, app, etc.).
- Schedules appointment or follow-up reminders tied to specific patients and marks them as sent once delivered.
- Logs basic medication adherence information per patient and medication code.
- Records health education touchpoints so teams can track which topics have been delivered to which patients.
- Captures satisfaction survey responses with scores and free‑text comments for quality teams to review.

The contract uses Clarity maps and counters to keep patient-centric data organized while enforcing a single admin principal for write operations so only the engagement platform can mutate records.
