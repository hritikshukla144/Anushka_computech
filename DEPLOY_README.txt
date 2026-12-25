ANUSHKA STOCK & DISPATCH TRACKER — standalone app
Deploy guide (Hinglish)
====================================================

YEH KYA HAI
------------
Yeh wahi Tracker app hai jo Claude artifact me tha (Dashboard, Quotes, Attendance,
Stock In/Out, Pending Invoices, Expenses, Payments, Assets & Tools) — ab ek
standalone Node.js + PostgreSQL app ke roop me, taki apne khud ke Azure par
tracker.anushkacomputech.com se chal sake.

Yeh LIVE ERP (anushka-erp-app) se BILKUL ALAG hai — naya, independent App Service
+ naya, independent database. ERP ko koi risk nahi, koi link nahi.

FILES (is zip me)
------------------
server.js        - Node.js server (http + pg, no framework)
package.json     - dependency list (sirf "pg")
node_modules/    - dependency already installed, seedha upload kar sakte ho
index.html       - poora app (UI) — isse change mat karna
schema.sql       - database table banane ka SQL (ek baar chalana hai)

STEP 1 — Naya Azure App Service banao
---------------------------------------
- Runtime: Node 18 ya 20 (LTS)
- Naya, alag App Service — ERP wale se mila mat dena
- Region same rakho jaha ERP hai (fast rahega)

STEP 2 — Database banao
-------------------------
- Azure Database for PostgreSQL (Flexible Server) — naya, chhota/cheapest tier
  bhi chalega (yeh app bahut halka hai)
- Database ka naam: anushka_tracker (ya jo bhi naam pasand ho)
- Connection string milega jaisa:
    postgres://USERNAME:PASSWORD@SERVERNAME.postgres.database.azure.com:5432/anushka_tracker?sslmode=require

STEP 3 — schema.sql chalao (SIRF EK BAAR)
-------------------------------------------
Kudu SSH se ya kisi bhi psql client se:
    psql "postgres://USERNAME:PASSWORD@SERVERNAME.postgres.database.azure.com:5432/anushka_tracker?sslmode=require" -f schema.sql
Yeh ek "documents" table banayega — bas itna hi, baaki sab app apne aap karega.

STEP 4 — App Service me Environment Variables set karo
----------------------------------------------------------
Azure Portal → App Service → Configuration → Application settings:

  DATABASE_URL   = postgres://USERNAME:PASSWORD@SERVERNAME.postgres.database.azure.com:5432/anushka_tracker?sslmode=require
  TRACKER_USER   = (jo bhi username team ke liye chuno, e.g. "anushka")
  TRACKER_PASS   = (ek strong password)
  PORT           = (Azure khud set karta hai — chhedo mat)

TRACKER_USER / TRACKER_PASS hi poori team ka SHARED LOGIN hai — jab koi
tracker.anushkacomputech.com kholega, browser khud ek login box dikhayega
(username/password), jo yahi do cheezein maangega. Alag-alag account/signup
nahi hai — sabko yehi ek username+password use karna hoga.

STEP 5 — Files upload karo (Kudu — jaise ERP me karte ho)
------------------------------------------------------------
- server.js, package.json, node_modules/, index.html, schema.sql — sab
  App Service ke root (wwwroot) me daal do, bilkul ERP wale style me.
- Startup command (agar poochhe to): node server.js

STEP 6 — Custom domain bind karo
-----------------------------------
- tracker.anushkacomputech.com ko is naye App Service par point karo
  (Custom domains + SSL — jaise ERP domain ke liye kiya tha, wahi steps).

BAS, HO GAYA
-------------
- Koi bhi browser se tracker.anushkacomputech.com kholo → login box aayega →
  TRACKER_USER/TRACKER_PASS daalo → app khul jayega.
- Data PostgreSQL me save hota hai, team ke sab members ko dikhega (~4 second
  ke andar auto-refresh ho jata hai — real-time jaisa hi lagta hai, Google
  Sheets jaise thoda delay ke saath).
- A4 PDF chahiye kisi quote ka? Woh is app se nahi banta — Quote No. bata ke
  Claude chat me bol do, turant Classic/Modern/Compact PDF bana ke bhej denge
  (jaise KRA letterhead banaya tha).

AGAR KUCH PROBLEM AAYE
------------------------
- "DATABASE_URL is not set" / "TRACKER_USER/TRACKER_PASS are not set" error
  App Service logs me dikhe → Configuration me environment variables check karo.
- Login box baar-baar aaye → TRACKER_USER/TRACKER_PASS App Service me sahi se
  set hain ya nahi, dekh lo (typo na ho).
- Yeh sab maine apne local test database par chala ke test kiya hai (saari
  9 tabs — Dashboard, Quotes, Attendance, Stock In/Out, Pending Invoices,
  Expenses, Payments partial-payment, Assets & Tools) — sab clean chala,
  koi error nahi.
