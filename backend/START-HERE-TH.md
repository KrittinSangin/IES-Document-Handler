# IES Walking Skeleton — คู่มือรับช่วง Backend (Issue #3)

เป้าหมายรอบนี้คือเปิดเว็บบน Staging แล้วดูได้ว่า API เชื่อมต่อ MySQL ได้หรือไม่ ยังไม่ต้องขึ้น Production

## 1. วางไฟล์ตรงไหน

ใช้ repo เดิม https://github.com/KrittinSangin/IES-Document-Handler
เปิด Terminal ที่ราก repo ตรวจ git status เก็บงานค้างให้เรียบร้อย แล้วสร้าง branch ก่อนวางไฟล์ ตัวอย่างนี้ใช้ docs เป็นฐานเพราะมี db/schema.sql หากทีมย้าย schema ไป branch อื่นแล้วให้ใช้ฐานตามทีม

    git fetch origin
    git switch --no-track -c feature/backend-skeleton origin/docs

ถ้ามี branch นี้อยู่แล้วให้สลับไปใช้ branch เดิม แทนการสร้างซ้ำ

แตก ZIP ไว้ข้างนอกก่อน แล้วคัดลอก backend ทั้งโฟลเดอร์ไปวางข้าง db และ docs หากมี backend อยู่แล้วให้เทียบไฟล์ก่อนรวม อย่าวางซ้อนเป็น backend/backend

    IES-Document-Handler/
    ├── backend/
    │   ├── package.json
    │   ├── src/
    │   ├── public/
    │   └── test/
    ├── db/schema.sql
    └── docs/

ZIP มีเฉพาะ backend ส่วน db/schema.sql ใช้ไฟล์เดิมใน repo

## 2. Build และ Test บนเครื่อง

ใช้ Node.js 24 และ pnpm 11 จากราก repo รัน

    cd backend
    pnpm install --frozen-lockfile
    pnpm build
    pnpm test

คาดหวัง 4 tests ผ่าน คำสั่ง test คอมไพล์ TypeScript อีกครั้งและจำลองผลการเชื่อมต่อ จึงต้องตรวจ MySQL จริงแยกด้วย

## 3. ต่อ MySQL และเปิดเว็บ

- ใน MySQL 8.0 สร้างฐานทดสอบ ies ที่ว่าง เลือกเป็น default schema แล้วรัน ../db/schema.sql ครั้งเดียว ถ้ามี 11 ตารางแล้วให้ข้ามการสร้างซ้ำ
- สร้างบัญชีแอปที่เข้าใช้ฐานนี้ได้ ใน backend คัดลอก .env.example เป็น .env แล้วกรอก DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD และ PORT อย่าส่ง .env หรือคีย์ส่วนตัวขึ้น Git
- สำหรับ MySQL 8 ในเครื่องที่ใช้ caching_sha2_password ให้ตั้ง DB_PUBLIC_KEY_PATH เป็นพาธ public_key.pem ที่เชื่อถือได้ของ MySQL ส่วนฐานระยะไกลให้ใช้ TLS และ DB_CA_PATH ตามผู้ให้บริการ
- รัน pnpm start ใน backend เปิด http://localhost:3000/ และ http://localhost:3000/api/health หากเปลี่ยน PORT ให้แก้เลขพอร์ตในลิงก์ด้วย

## 4. Push และเปิด Pull Request

กลับมาที่ราก repo ใช้บัญชีที่มีสิทธิ์เขียน ตรวจรายการไฟล์ก่อน commit

    cd ..
    git add -- backend/
    git diff --cached --name-only
    git commit -m "Add IES backend walking skeleton and MySQL health check"
    git push -u origin HEAD

เปิด PR เข้า branch ที่ทีมตกลง ระบุ Related to #3 และผลทดสอบ ให้เพื่อน review ถ้าเจอ 403 ให้เจ้าของ repo ตรวจสิทธิ์ Write ของบัญชีที่ push

## 5. ตั้ง CI ก่อน Merge

DevOps ตรวจ workflow ใน .github/workflows/ ที่ราก repo ถ้ายังไม่มีให้สร้างใน GitHub Actions ให้รันตอนเปิดหรืออัปเดต PR และ push เข้า branch หลัก

- Checkout โค้ด ติดตั้ง pnpm 11 และ Node.js 24
- ตั้ง working-directory ของคำสั่ง run เป็น backend แล้วรัน pnpm install --frozen-lockfile, pnpm build และ pnpm test ตามลำดับ
- ตอนนี้ยังไม่มี lint script หากทีมกำหนดให้ตรวจ lint ให้เพิ่มเครื่องมือและ script ก่อนเรียก
- เมื่อ CI ผ่านและ review อนุมัติแล้วจึง merge ตรวจว่า branch ที่จะ deploy มี backend และ db/schema.sql ครบ

## 6. Deploy ขึ้น Staging และตรวจรับ

- บนระบบโฮสต์ให้เลือก branch ที่ merge แล้ว ตั้ง Root Directory เป็น backend ใช้ Node.js 24 และ pnpm 11
- Build command ใช้ pnpm install --frozen-lockfile && pnpm build โดยติดตั้ง devDependencies ในขั้น build ด้วย
- Start command ใช้ pnpm start และใช้ PORT ที่โฮสต์กำหนด
- เตรียม MySQL สำหรับ staging ตามข้อ 3 โดยใช้ schema จากราก repo ตั้งค่า DB_* ผ่าน Environment Variables ของโฮสต์ ใช้ชื่อโฮสต์ฐานข้อมูลที่เชื่อมต่อได้จากเครื่องรัน API
- ตรวจผ่าน URL ของ staging จากเครื่องอื่น หน้า / ต้องโหลดได้ และ /api/health ต้องตอบ 200 พร้อม database=connected
- บนฐานทดสอบแยก ลองตัดการเชื่อมต่อแล้วกด Check again ต้องได้ 503 และหน้าเว็บแสดง Service unavailable เมื่อต่อกลับต้องได้ 200 อีกครั้ง ห้ามปิดฐานที่ผู้อื่นใช้งานอยู่
- แนบลิงก์ PR, CI run, URL staging และผลทดสอบใน Issue #3 แล้วอัปเดตบอร์ดตามเกณฑ์ของทีม

หน้าเว็บนี้เป็นหน้า HTML ทดสอบที่ Express ให้บริการ หากทีมใช้ Next.js ที่หน้า / ให้ Frontend เรียก /api/health และแสดงสถานะตามเดิม
