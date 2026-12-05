# Release Schema Notes

The consolidated schema contains seven InnoDB tables: `owner`, `veterinarian`, `pet`, `appointment`, `vaccination_record`, `vet_availability`, and `app_user`. It is derived from the existing Week 13 schema, Week 14 availability table, and Week 15 authentication table.

The Week 14 schedule seed contains 142 consecutive dates from 2026-11-10 through 2027-03-31 for three veterinarians (IDs 3001, 3002, 3003), for 426 schedule rows. Historical seeded appointments are reflected in the starting availability values on their corresponding dates.

The three views are `vw_appointment_overview`, `vw_pet_vaccination_history`, and `vw_week15_appointment_report`. The report view name is retained for continuity with the existing Week 15 reporting permission model.

A fresh seed database contains 3 owners, 3 veterinarians, 4 pets, 4 appointments, 4 vaccination records, and 426 availability rows. Two `app_user` rows appear only after the private BCrypt user-seed template is run. Extra UAT records will alter these totals; record actual counts.
