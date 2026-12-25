ANUSHKA STOCK & DISPATCH TRACKER — OFFICE LAN install (Windows)
====================================================================

YEH KYA HAI
------------
Yeh wahi Tracker app hai (Dashboard, Quotes, Attendance, Stock In/Out,
Inventory, Pending Invoices, Expenses, Payments, Assets & Tools) — is
baar bina Azure ke, sirf ek office PC pe install karke. Sirf office
WiFi/LAN pe hi khulega, internet ki zarurat nahi padegi use karne ke liye.

Maine assume kiya hai ki server wala PC Windows chalata hai (zyada office
PCs Windows hote hain) — agar woh Linux/Mac hai to bata dena, steps
thode alag honge lekin app wahi rahega.

JIS PC PE INSTALL KAROGE, USKO DHYAN RAKHO
--------------------------------------------
- Woh PC roz-marra wala PC na ho (jo log band kar dete hain) — koi chhota
  dedicated system ya old PC jo hamesha ON rahe, best hai.
- Office WiFi/LAN se connected ho.

FILES (is zip me)
------------------
server.js              - Node.js server (http + pg)
package.json            - dependency list
node_modules/           - dependency already installed, kuch karne ki zarurat nahi
index.html              - poora app (UI) — isse change mat karna
schema.sql              - database table banane ka SQL (ek baar chalana hai)
start.bat               - double-click karke app start karne ka shortcut (black window wala)
install_service.bat     - app ko black-window-free BACKGROUND SERVICE banane ke liye (Step 12 dekho)
uninstall_service.bat   - background service hatane ke liye

STEP 1 — Node.js install karo
--------------------------------
https://nodejs.org se "LTS" version download karke install karo
(seedha Next-Next-Finish, kuch special nahi).

Check karne ke liye: Start menu me "cmd" likho, Command Prompt kholo,
likho: node --version
Kuch version number dikhna chahiye (jaise v20.x.x).

STEP 2 — PostgreSQL install karo
------------------------------------
https://www.postgresql.org/download/windows/ se installer download
karke install karo. Install ke dauraan jo "postgres" user ka password
poochega, woh yaad rakhna (yahi password baad me start.bat me daalna hai).
Port wahi default (5432) rehne do.

STEP 3 — Database banao
-------------------------
Start menu me "pgAdmin" kholo (PostgreSQL ke saath aata hai) ya
Command Prompt se:
    "C:\Program Files\PostgreSQL\16\bin\psql.exe" -U postgres
(password dalna, jo Step 2 me set kiya tha)

Phir yeh likho:
    CREATE DATABASE anushka_tracker;
    \q

Phir schema chalao (isi zip ke folder se, Command Prompt me):
    "C:\Program Files\PostgreSQL\16\bin\psql.exe" -U postgres -d anushka_tracker -f schema.sql
(Agar PostgreSQL ka version 16 nahi hai to path me number badal dena.)

STEP 4 — Files is PC pe rakho
--------------------------------
Is poori zip ko extract karke kahi rakh do, jaise:
    C:\AnushkaTracker\

STEP 5 — start.bat edit karo
--------------------------------
start.bat ko Notepad se kholo, yeh 4 lines edit karo:
    DATABASE_URL  - "YOUR_DB_PASSWORD" ki jagah Step 2 wala postgres password daalo
    TRACKER_USER  - poori team ka shared username (jo bhi chaho, e.g. "anushka")
    TRACKER_PASS  - ek strong shared password
    PORT          - 8080 hi rehne do (jab tak koi conflict na ho)

Save karo.

STEP 6 — Start karo
----------------------
start.bat par double-click karo. Ek kaali window khulegi jisme likha
aayega "Anushka Stock & Dispatch Tracker listening on port 8080" —
yeh window band mat karna, isi se app chal raha hai.

Apne hi PC pe browser kholke check karo: http://localhost:8080
Login box aayega — TRACKER_USER/TRACKER_PASS daalo jo Step 5 me set kiya.

STEP 7 — Windows Firewall me allow karo (taki baaki PCs bhi khol sakein)
---------------------------------------------------------------------------
Pehli baar jab start.bat chalega, Windows ek popup dega
"Windows Defender Firewall has blocked some features of this app" —
usme "Private networks" tick karke "Allow access" dabao.

(Agar popup miss ho gaya: Control Panel > Windows Defender Firewall >
Allow an app through firewall > Node.js ko dhundo aur "Private" tick karo.)

STEP 8 — Is PC ka IP address pata karo
------------------------------------------
Command Prompt me likho: ipconfig
"IPv4 Address" wali line dekho, jaise 192.168.1.50 — yahi address
poori team ko dena hai.

STEP 9 — IP address FIXED karo (zaroori — nahi to kabhi kabhi badal sakta hai)
----------------------------------------------------------------------------------
Best tarika: apne WiFi router ke settings me jao (browser me router ka
IP daalke, jaise 192.168.1.1) aur is PC ke liye "DHCP Reservation" /
"Static Lease" laga do (is PC ka MAC address use karke — ipconfig /all
se MAC address milega "Physical Address" ke saamne). Isse PC ko hamesha
wahi IP milega, Windows me kuch change karne ki zarurat nahi.

STEP 10 — Poori team is address se kholegi
-----------------------------------------------
Office WiFi se connected kisi bhi PC/laptop/phone ke browser me:
    http://192.168.1.50:8080
(apna wala actual IP daalna Step 8 se)
Login box aayega — TRACKER_USER/TRACKER_PASS.

STEP 11 — PC restart hone pe app apne aap start ho jaye (optional par recommended)
---------------------------------------------------------------------------------------
- Win + R dabao, likho: shell:startup, Enter dabao — ek folder khulega.
- start.bat ka ek SHORTCUT bana ke is folder me paste kar do
  (start.bat pe right-click > Create shortcut > shortcut ko shell:startup
  folder me copy karo).
- Ab jab bhi PC restart hoga, kaali window apne aap khul jayegi aur app
  start ho jayega. (PostgreSQL khud Windows service ke roop me already
  auto-start hoga, usko kuch nahi karna.)

STEP 12 — Black window hataake BACKGROUND SERVICE banao (optional, recommended)
-------------------------------------------------------------------------------------
Abhi tak start.bat se app chalate ho to ek black/kaali Command Prompt window
khuli rehti hai — usko band karoge to app bhi band ho jayega. Agar chaho ki
koi kaali window hi na dikhe, aur PC restart hone pe bhi app khud-ba-khud
chalu ho jaye (Step 11 ki tarah shortcut ki bhi zarurat nahi), to app ko
Windows SERVICE bana sakte ho:

  1. https://nssm.cc/download se "nssm-2.24.zip" download karo (free tool,
     Windows service banane ke liye).
  2. Zip extract karo, usme "win64" folder ke andar "nssm.exe" milegi —
     usko copy karke isi app wale folder me paste kar do (jahan server.js,
     start.bat hain, wahi).
  3. install_service.bat file pe RIGHT-CLICK karo > "Run as administrator".
  4. Agar abhi tak start.bat me DB password / username / password set nahi
     kiya, to install_service.bat ko bhi Notepad se kholke wahi 5 lines
     (DATABASE_URL, TRACKER_USER, TRACKER_PASS, PORT) edit kar do, phir
     Run as administrator se chalao.
  5. "DONE!" message aayega. Ab black window ki zarurat nahi — app
     background me service ke roop me chalta rahega, aur PC restart
     hone pe bhi khud start ho jayega.
  6. Check karne ke liye: Windows "Services" app kholo (Start menu me
     "Services" search karo), list me "AnushkaTracker" dhoondo —
     status "Running" dikhna chahiye.
  7. Agar kabhi service hatani ho (wapas start.bat wale tarike pe jana ho),
     to uninstall_service.bat ko bhi Run as administrator se chalao.

Agar ye service wala tarika use karte ho to Step 11 (startup folder shortcut)
karne ki zarurat nahi — service khud hi auto-start ho jata hai.

BAS, HO GAYA
-------------
- Roz office me koi bhi http://<is-PC-ka-IP>:8080 khol ke use kar sakta hai.
- Data PostgreSQL me, is PC pe hi, safe rehta hai — internet ki zarurat nahi.
- A4 PDF chahiye kisi quote ka? Quote No. bata ke Claude chat me bol do.

NAYA: OFFLINE ENTRY + AUTO SYNC
---------------------------------
- Agar server wala PC band ho jaye ya network/internet thoda down ho
  jaye, to bhi app me entry karte raho — Stock In, Stock Out, Vendor/
  Item Master, sab kuch chalega. Har cheez tumhare apne computer ke
  andar (browser ke local database) me turant save ho jati hai.
- Top bar me, Admin ke paas, ek chhota chip dikhega "Offline — N
  pending" jab connection na ho. Jaise hi server/network wapas aa
  jaye, chip khud "Syncing..." phir "Synced" dikhayega — sab pending
  entries apne aap server pe chali jayengi. Koi duplicate entry nahi
  banegi, koi data loss nahi hoga.
- Agar poora browser tab band karke dobara khologe jab abhi bhi
  offline ho, to tab reload ke liye bhi connection chahiye hoga
  (ye normal web page hai, koi special app install nahi) — isliye
  tab ko khula hi rehne do jab tak server wapas na aaye. Entry karne
  ke beech me bas connection drop ho jaye to koi dikkat nahi.

AGAR KUCH PROBLEM AAYE
------------------------
- "node is not recognized" error -> Node.js install nahi hua / PC restart
  nahi kiya install ke baad.
- start.bat kholte hi window band ho jaye -> ek baar Command Prompt se
  khud node server.js chala ke error padhna (Notepad me likhe commands
  copy karke Command Prompt me paste karo, error dikh jayega).
- Doosre PC se site na khule -> Firewall step (Step 7) check karo, aur
  dono PCs same WiFi/LAN pe hain ya nahi dekho (guest WiFi alag hota hai).
- IP address kabhi kabhi badal jata hai -> Step 9 (DHCP reservation)
  dobara check karo.

Yeh maine apne local test database par poora chala ke test kiya hai —
saari 10 tabs (Dashboard se Assets & Tools tak, Inventory/old-stock
feature samet) clean chali, koi error nahi.
