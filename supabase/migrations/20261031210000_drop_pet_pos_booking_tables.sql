-- Cleanup migration: drop all pet-salon/POS/booking tables.
-- Applied live 2026-10-31 via pooler connection.
-- commerce_deposits is KEPT (owner directive: for bulk/large orders from admin).
-- CASCADE drops all FK constraints that reference these tables.

DROP TABLE IF EXISTS public.bookings CASCADE;
DROP TABLE IF EXISTS public.crm_rebooking_recommendations CASCADE;
DROP TABLE IF EXISTS public.crm_appointments CASCADE;
DROP TABLE IF EXISTS public.crm_pets CASCADE;
DROP TABLE IF EXISTS public.breed_enrichment_cache CASCADE;
DROP TABLE IF EXISTS public.pawzly_ai_preferences CASCADE;
DROP TABLE IF EXISTS public.pawzly_chat_sessions CASCADE;
DROP TABLE IF EXISTS public.pawzly_chat_messages CASCADE;
DROP TABLE IF EXISTS public.pos_stock_alerts CASCADE;
DROP TABLE IF EXISTS public.commerce_register_closures CASCADE;
DROP TABLE IF EXISTS public.commerce_register_sessions CASCADE;
DROP TABLE IF EXISTS public.commerce_registers CASCADE;
DROP SCHEMA IF EXISTS clinical CASCADE;

-- Tables that didn't exist (never created in this DB):
-- commitment_booking_fields, crm_pet_vaccinations, crm_grooming_records,
-- grooming_partner_applications, vet_partner_applications,
-- pharmacy_partner_applications, vet_notifications
