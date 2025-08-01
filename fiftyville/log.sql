-- Keep a log of any SQL queries you execute as you solve the mystery.
SELECT id, description FROM crime_scene_reports WHERE year = 2024 AND month = 7	AND day = 28 AND street LIKE '%Humphrey%';
-- all of the witnesses mentioned the bakery at 10:15
SELECT id, activity, license_plate FROM bakery_security_logs WHERE year = 2024 AND month = 7 AND day = 28 AND hour = 10 AND minute < 15;
-- this reveals that two people entered the bakery between 10:00 AM and 10:15 AM with license plates R3G7486 and 13FNH73 but I want to get a better look like if people came in before that
SELECT id, activity, license_plate FROM bakery_security_logs WHERE year = 2024 AND month = 7 AND day = 28 AND hour <10;
-- a ton of people entered and exited on 7/28/2024 before 10:00 AM so I looked carefully through it and turns out there are a lot of people with different license plates who came in and didn't leave before
-- 10:15, there are 11 people total who entered and then didn't leave before 10:15
--  L93JTIZ 94KL13X 1106N58 322W7JE 0NTHK55 4328GD8 5P2BI95 6P58WS2 G412CB7 R3G7486 13FNH73 here are their plates
-- So I was kind of stuck and ran .schema again, at which point i decided to look at the witness interviews
SELECT id, name, transcript FROM interviews WHERE year = 2024 AND month = 7 AND day >= 28;
-- Ruth says the thief left the bakery within 10 minutes of the crime.
-- Eugene says he saw the thief withdrawing some money from the ATM on Leggett street. I will have to check the date and time of this (id 162) to see what morning he is referring to.
-- Raymond says the thief called someone for less than a minute and said they will take the earliest flight out of Fiftyville the next day (so check for early 7/29 flights)
-- this call happened as they were leaving the bakery so same day and right after
SELECT name, year, month, day, transcript FROM interviews WHERE id = 162;
-- ok so it was still on the day of the crime (for Eugene)
-- now I want to check the bakery activity again for someone leaving from 10:15 to 10:25
SELECT id, activity, license_plate FROM bakery_security_logs WHERE year = 2024 AND month = 7 AND day = 28 AND hour = 10 AND minute >= 15 AND minute <= 25;
-- from this we were able to eliminate 3 suspects 1106N58 R3G7486 13FNH73 who did not leave the bakery within 10 minutes of the crime
-- now I'll find out their names so that I can have the 8 suspects names
SELECT id, name, phone_number, passport_number, license_plate FROM people WHERE license_plate LIKE 'L93JTIZ' OR license_plate LIKE '94KL13X' OR license_plate LIKE '322W7JE' OR license_plate LIKE '0NTHK55' OR license_plate LIKE '4328GD8' OR license_plate LIKE '5P2BI95' OR license_plate LIKE '6P58WS2' OR license_plate LIKE 'G412CB7';
-- ok so from that we got a table of the information of all those people which we can use later
-- now I will check calls right after the robbery
SELECT id, caller, receiver, duration FROM phone_calls WHERE year = 2024 AND month = 7 AND day = 28;
--okay thats a lot ill add duration too
SELECT id, caller, receiver, duration FROM phone_calls WHERE year = 2024 AND month = 7 AND day = 28 AND duration<60;
-- now to compare this list of callers with the list of people who left the crime scene 10 minutes within the time, this narrows it down to Sofia, Diana, Kelsey, and Bruce
-- now I will check the ATM records, first I will check when Eugene arrived at Emma's bakery because the thief withdrew money before that
SELECT license_plate FROM people WHERE name LIKE "Eugene";
-- his license plate is 47592FJ
SELECT id, activity, license_plate, hour, minute FROM bakery_security_logs WHERE license_plate LIKE '47592FJ';
-- he came in at 8:53 so before then but this is kind of useless because transactions table has no time
SELECT id, account_number, atm_location, transaction_type FROM atm_transactions WHERE year = 2024 AND month = 7 AND day = 28 AND atm_location LIKE 'Leggett Street';
-- want to get bank acc nums of the 4 suspects
SELECT person_id, account_number, creation_year FROM bank_accounts WHERE person_id = 398010 or person_id = 514354 or person_id = 560886 or person_id = 686048;
-- ok looks like not all of them have bank accounts so we can narrow it down further to the 2 who have, Diana and Bruce whose acc numbers are 26013199 and 49610011 respectively and they both made withdrawals that day
-- now I will check the flights and find the earliest one away from fiftyville
SELECT id, full_name FROM airports WHERE city LIKE "Fiftyville";
-- so the id is 8
SELECT id, year, month, day, hour, minute, destination_airport_id FROM flights WHERE origin_airport_id = 8 AND month >= 7 AND day >=28;
--narrow it down a bit with the day
SELECT id, year, month, day, hour, minute, destination_airport_id FROM flights WHERE origin_airport_id = 8 AND month >= 7 AND day =28;
-- destination id is 5, flight id is 4
SELECT passport_number FROM passengers WHERE flight_id = 6 AND passport_number = 3592750733 OR passport_number = 5773159633;
-- so this confirms Bruce was the one on the earliest flight out and he was the robber, now we can go back to the table of phone calls and find uot that Bruce was calling 375 555 8161
SELECT name FROM people WHERE phone_number LIKE '(375) 555-8161';
-- he was calling Robin, and now we use the dest id (4) to find out where they went
SELECT city FROM airports WHERE id = 4;
-- NYC!
