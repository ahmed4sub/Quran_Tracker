from PyQt5.QtCore import QObject, pyqtSignal, pyqtSlot, pyqtProperty
import sqlite3
import os
from database.database import KhatmaDB
from datetime import datetime, date, time, timedelta
from PyQt5.QtCore import QTimer

#import pywhatkit
import webbrowser
import urllib.parse
from hijri_converter import Gregorian

class Backend(QObject):

    clientsChanged = pyqtSignal()
    juzDataChanged = pyqtSignal()
    hijriDateChanged = pyqtSignal()

    khatmaNumberChanged = pyqtSignal()
    gregorianDateChanged = pyqtSignal()
    
    
    def __init__(self):
        super().__init__()
        self.db = KhatmaDB()

        self._clients = []
        self._juz_summary = []

        self.refresh_clients()
        self.refresh_juz_data()

        self._hijri_date = ""
        self.update_hijri_date()


    @pyqtProperty(int, notify=khatmaNumberChanged)
    def currentKhatma(self):
        return self.get_current_khatma_number()

    @pyqtProperty(str, notify=gregorianDateChanged)
    def gregorianDate(self):
        # Format: 10 مارس 2026
        # You can use a dictionary for Arabic months if you want them in Arabic
        months = {
            1: "يناير", 2: "فبراير", 3: "مارس", 4: "أبريل", 5: "مايو", 6: "يونيو",
            7: "يوليو", 8: "أغسطس", 9: "سبتمبر", 10: "أكتوبر", 11: "نوفمبر", 12: "ديسمبر"
        }
        today = date.today()
        return f"{today.day} {months[today.month]} {today.year}"

    def update_hijri_date(self):
        """Converts today's date to Hijri format with Arabic month names."""
        today = date.today()
        # Convert: Gregorian -> Hijri
        hijri = Gregorian(today.year, today.month, today.day).to_hijri()
        
        # 'ar' specifies the Arabic language for the month name
        arabic_month = hijri.month_name('ar') 
        
        # Result: "21 رمضان 1447"
        self._hijri_date = f"{hijri.day} {arabic_month} {hijri.year}"
        self.hijriDateChanged.emit()


    def get_current_khatma_number(self):
        """Calculates the current Khatma count based on days passed since start_date."""
        cursor = self.db.conn.cursor()
        
        # 1. Get the start date and the base count from settings
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        start_date_str = cursor.fetchone()[0]
        
        cursor.execute("SELECT value FROM settings WHERE key='base_khatma_count'")
        base_count = int(cursor.fetchone()[0])
        
        # 2. Calculate days passed
        start_date_obj = date.fromisoformat(start_date_str)
        days_passed = (date.today() - start_date_obj).days
        
        # 3. Current Khatma = Base + Days Passed
        # March 3 (Day 0) = 186
        # March 10 (Day 7) = 193
        return base_count + days_passed

    @pyqtProperty(str, notify=hijriDateChanged)
    def hijriDate(self):
        return self._hijri_date


    #add new member to database
    @pyqtSlot(str, str, int)
    def add_new_member(self, name, phone, group_id):
        cursor = self.db.conn.cursor()
        cursor.execute("PRAGMA foreign_keys = ON;")
        try:
            cursor.execute("INSERT INTO members (name, phone, group_id) VALUES (?, ?, ?)", 
                        (name, phone, group_id))
            self.db.conn.commit()
            self.refresh_clients()  # Update list
            print("member added succesfully ->" + name + phone)
            return True
        except sqlite3.IntegrityError:
            return False  # Phone already exists


     # Expose clients to QML as a QVariantList so it can be used directly
    @pyqtProperty("QVariantList", notify=clientsChanged)
    def clients(self):
        return self._clients


    @pyqtProperty("QVariantList", notify=juzDataChanged)
    def juzSummaryList(self):
        return self._juz_summary

        
    '''
    @pyqtSlot()
    def refresh_clients(self):
        cursor = self.db.conn.cursor()
        cursor.execute("PRAGMA foreign_keys = ON;")
        cursor.execute("""
            SELECT id, name, phone, group_id
            FROM members
            ORDER BY id ASC
        """)
        self._clients = [
            {
                "id": row[0],
                "name": row[1],
                "phone": row[2],
                "group_id": row[3],
            }
            for row in cursor.fetchall()
        ]
        self.clientsChanged.emit()
     '''
    @pyqtSlot()
    def refresh_clients(self):
        cursor = self.db.conn.cursor()
        cursor.execute("SELECT id, name, phone, group_id FROM members WHERE is_active=1 ORDER BY id ASC")
        rows = cursor.fetchall()
        
        new_list = []
        for row in rows:
            m_id, name, phone, g_id = row
            
            # Calculate what they are reading today for display purposes
            current_juz = self.db.get_current_juz_for_group(g_id)
            
            new_list.append({
                "id": m_id,
                "name": name,
                "phone": phone,
                "group_id": g_id,             # The REAL database ID (e.g., 1)
                "display_juz": str(current_juz).zfill(2) # The MOVING Juz (e.g., 07)
            })
        
        self._clients = new_list
        self.clientsChanged.emit() 
    

    @pyqtSlot()
    def refresh_juz_data(self):
        """Prepares data for the 30 Juz rows, now with daily rotation."""
        today = date.today().isoformat()
        cursor = self.db.conn.cursor()

        # 1. Clear the current list to break the cache
        self._juz_summary = []
        self.juzDataChanged.emit()
        
        juz_rows = []
        for juz_num in range(1, 31):
            # 1. NEW LOGIC: Calculate which Group ID belongs to this Juz today
            # We use the inverse formula to find the group
            cursor.execute("SELECT value FROM settings WHERE key='start_date'")
            ref_date = date.fromisoformat(cursor.fetchone()[0])
            days_passed = (date.today() - ref_date).days
            
            # This formula finds the Group ID that is currently assigned to juz_num
            target_group_id = ((juz_num - 1 - days_passed) % 30) + 1
            
            # 2. Now fetch members for that specific group
            cursor.execute("""
                SELECT m.id, m.name, 
                    (SELECT status FROM daily_progress 
                        WHERE member_id = m.id AND reading_date = ?) as status
                FROM members m
                WHERE m.group_id = ? AND m.is_active = 1
            """, (today, target_group_id))
            
            members_in_juz = []
            for row in cursor.fetchall():
                members_in_juz.append({
                    "member_id": row[0],
                    "name": row[1],
                    "status": row[2] if row[2] is not None else 0
                })

            juz_rows.append({
                "juz": str(juz_num).zfill(2),
                "member_objects": members_in_juz
            })

        self._juz_summary = juz_rows
        self.juzDataChanged.emit()


    @pyqtSlot(int, int, bool)
    def toggle_progress(self, member_id, juz_num, is_checked):
        """Saves the checkbox state to the daily_progress table."""
        status = 1 if is_checked else 0
        self.db.mark_progress(member_id, juz_num, status)
        # No need to refresh the whole list, just save to DB


    @pyqtSlot(result="QVariantList")
    def get_clients(self):
        """
        Kept for backwards compatibility; currently just returns the cached
        clients list that is also exposed as the 'clients' property.
        """
        return self._clients



    @pyqtSlot(result=str)
    def generate_whatsapp_report(self):
        # 1. Setup Dates & Khatma Number
        khatma_num = self.get_current_khatma_number()
        today_date = date.today()
        today_iso = today_date.isoformat()
        hijri_date = self.hijriDate
        
        cursor = self.db.conn.cursor()

        # 2. Get Rotation Info (Same logic as refresh_juz_data)
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        ref_date = date.fromisoformat(cursor.fetchone()[0])
        days_passed = (today_date - ref_date).days

        # 3. Build Header
        msg = [
            "*═📖🕋﷽🕋📖═*",
            f"*{self.get_day_name_arabic(today_date)} {hijri_date}*",
            f"    *الموافق {today_date}*",
            "     📖 *الورد  اليومي*📖",
            f"            *الختمة ({khatma_num})*",
            "    🤲🕋🕋🕋🕋🕋🕋🤲\n"
        ]

        # 4. Generate Juz Lines Dynamically
        for juz_num in range(1, 31):
            # Find which Group ID is assigned to this Juz today
            target_group_id = ((juz_num - 1 - days_passed) % 30) + 1
            
            # Count total members in this group and how many finished today
            cursor.execute("""
                SELECT 
                    COUNT(m.id) as total,
                    SUM(CASE WHEN dp.status = 1 THEN 1 ELSE 0 END) as finished
                FROM members m
                LEFT JOIN daily_progress dp ON m.id = dp.member_id AND dp.reading_date = ?
                WHERE m.group_id = ? AND m.is_active = 1
            """, (today_iso, target_group_id))
            
            row = cursor.fetchone()
            total = row[0] if row[0] else 0
            finished = row[1] if row[1] else 0

            # Build the visual line
            juz_str = str(juz_num).zfill(2)
            checks = "✅" * finished
            remaining = "⭕" * (total - finished)
            
            # Only add the line if there are members assigned to this Juz
            if total > 0:
                msg.append(f"{juz_str}{checks}{remaining}")
            else:
                # If a group is empty, show empty circles or skip
                msg.append(f"{juz_str}⭕") 

        # 5. Build Footer
        msg.extend([
            "\n*ـ ــــــ ــــــــ ـــــــــ ـ*",
            "*📿🕋🕋🕋🕋🕋📿*",
            "⭕ *اجزاء تنتظر  التبليغ*",
            "✅ *اجزاء تمت قراءتها*",
            "*تقبل الله منا ومنكم صالح الأعمال* 🤲🏻",
            "\n*ـــــــــــــــــــــــ*",
            "*اللهم اجعلنا من أهل القرآن الذين هم أهلك وخاصتك* 🤍🌙"
        ])

        return "\n".join(msg)

    def get_day_name_arabic(self, d):
        days = {
            "Monday": "الاثنين", "Tuesday": "الثلاثاء", "Wednesday": "الأربعاء",
            "Thursday": "الخميس", "Friday": "الجمعة", "Saturday": "السبت", "Sunday": "الأحد"
        }
        return days[d.strftime("%A")]


    @pyqtSlot(int, str, str, int, result=bool)
    def edit_member(self, member_id, name, phone, group_id):
        # Simply call the update and return True
        self.db.update_member(member_id, name, phone, group_id)
        
        # Refresh the UI lists
        self.refresh_clients()
        self.refresh_juz_data()
        
        print(f"Member {name} updated successfully.")
        return True


    


    @pyqtSlot(int)
    def delete_member(self, member_id):
        self.db.deactivate_member(member_id)
        self.refresh_clients()
        self.refresh_juz_data()
        print(f"Member {member_id} deactivated.")


    @pyqtSlot()
    def send_to_whatsapp_auto(self):
        # 1. Get your report text (the one with the emojis and names)
        report_text = self.generate_whatsapp_report()
        
        # 2. Encode it so spaces and Arabic characters work in a URL
        encoded_report = urllib.parse.quote(report_text)
        
        # 3. Use the 'send' API link
        # This opens WhatsApp Web with the message ALREADY in the text box
        url = f"https://web.whatsapp.com/send?text={encoded_report}"
        
        webbrowser.open(url)


    @pyqtSlot()
    def reset_today_progress(self):
        """Resets all checkboxes for today and refreshes the UI."""
        today = date.today().isoformat()
        
        # 1. Clear the database records for today
        self.db.reset_daily_progress(today)
        
        # 2. Refresh the UI data so the circles/checks update
        self.refresh_juz_data()
        self.refresh_clients()
        
        print(f"Progress for {today} has been reset.")