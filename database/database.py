import sqlite3
import os
import sys
from datetime import datetime, date

class KhatmaDB:
    def __init__(self, db_path="shams_khatma.db"):

        # 1. Get the directory where THIS database.py file is located
        # This works on Windows, Linux, and PythonAnywhere
        base_dir = os.path.dirname(os.path.abspath(__file__))
        
        # 2. Join it with the database filename
        self.db_path = os.path.join(base_dir, db_path)
       
        #self.db_path = os.path.join(os.path.dirname(sys.executable), db_path)
        os.makedirs(os.path.dirname(self.db_path), exist_ok=True)
        self.conn = sqlite3.connect(self.db_path, check_same_thread=False)
        self.init_db()
        cursor = self.conn.cursor()
        # Run this once to sync Group 1 -> Juz 7 for March 9, 2026
        cursor.execute("UPDATE settings SET value = '2026-03-03' WHERE key = 'start_date'")
        self.conn.commit()

    def init_db(self):
        cursor = self.conn.cursor()
        # Run this once to set the base number for March 3rd
        #cursor.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('base_khatma_count', '186')")
        
        
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS members (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                phone TEXT DEFAULT "-" ,
                group_id INTEGER NOT NULL ,
                is_active BOOLEAN DEFAULT 1
            )
        ''')

        # Global settings to track the "Start Date" of the entire Khatma
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS settings (
                key TEXT PRIMARY KEY,
                value TEXT
            )
        ''')
        
        # Daily progress stays the same
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS daily_progress (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                member_id INTEGER,
                juz_number INTEGER,
                reading_date DATE,
                status INTEGER DEFAULT 0, -- 0: No, 1: Yes, 2: Subbed
                FOREIGN KEY(member_id) REFERENCES members(id)
            )
        ''')
        
        # Set a "Reference Start Date" if it doesn't exist
        cursor.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('start_date', ?)", 
                       (date(2024, 1, 1).isoformat(),))
        
        # This force-updates the date to March 3rd, 2026
        #cursor.execute("UPDATE settings SET value = '2026-03-03' WHERE key = 'start_date'")

        self.conn.commit()



    def mark_progress(self, member_id, juz_number, status):
        """Updates or inserts the reading status for a member today."""
        cursor = self.conn.cursor()
        today = date.today().isoformat()
        
        # Check if a record already exists for this member today
        cursor.execute('''
            SELECT id FROM daily_progress 
            WHERE member_id = ? AND reading_date = ?
        ''', (member_id, today))
        row = cursor.fetchone()

        if row:
            # Update existing record
            cursor.execute('''
                UPDATE daily_progress SET status = ?, juz_number = ? 
                WHERE id = ?
            ''', (status, juz_number, row[0]))
        else:
            # Create new record
            cursor.execute('''
                INSERT INTO daily_progress (member_id, juz_number, reading_date, status)
                VALUES (?, ?, ?, ?)
            ''', (member_id, juz_number, today, status))
        
        self.conn.commit()



    def get_current_juz_for_group(self, group_id):
        """
        Calculates what Juz a specific group should be reading today.
        """
        cursor = self.conn.cursor()
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        ref_date = date.fromisoformat(cursor.fetchone()[0])
        
        days_passed = (date.today() - ref_date).days
        # Formula: Group assigned Juz shifts by 1 every day
        current_juz = ((group_id - 1 + days_passed) % 30) + 1
        return current_juz

    def get_juz_management_data(self):
        """
        Returns data for your QML 'Juz Management' screen:
        Grouped by Juz, listing all members in that Juz today.
        """
        # 1. Get all active members
        cursor = self.conn.cursor()
        cursor.execute("SELECT id, name, group_id FROM members WHERE is_active=1")
        all_members = cursor.fetchall()

        # 2. Organize them into their current Juz
        juz_groups = {i: [] for i in range(1, 31)}
        
        for m_id, name, g_id in all_members:
            current_juz = self.get_current_juz_for_group(g_id)
            
            # Check progress for today
            cursor.execute("SELECT status FROM daily_progress WHERE member_id=? AND reading_date=?",
                           (m_id, date.today().isoformat()))
            row = cursor.fetchone()
            status = row[0] if row else 0
            
            juz_groups[current_juz].append({
                "id": m_id,
                "name": name,
                "status": status
            })
            
        return juz_groups



    def get_daily_status_report(self):
        """Returns a list of 30 integers representing the status of each Juz today."""
        cursor = self.conn.cursor()
        today = date.today().isoformat()
        
        # We want a list of 30 items, one for each Juz
        juz_status = []
        
        for juz_num in range(1, 31):
            # Count how many members are assigned to this Juz today and how many finished
            cursor.execute("""
                SELECT 
                    COUNT(m.id) as total_members,
                    SUM(CASE WHEN dp.status = 1 THEN 1 ELSE 0 END) as finished_members
                FROM members m
                LEFT JOIN daily_progress dp ON m.id = dp.member_id AND dp.reading_date = ?
                WHERE m.group_id = ? AND m.is_active = 1
            """, (today, juz_num))
            
            total, finished = cursor.fetchone()
            # Handle None values from SUM if no progress exists yet
            finished = finished if finished else 0
            
            # We store how many 'checkmarks' to show
            juz_status.append({
                "juz": juz_num,
                "total": total if total > 0 else 5, # Default to 5 if group is empty
                "finished": finished
            })
        
        return juz_status


    def update_member(self, member_id, name, phone, group_id):
        """Updates member data without worrying about duplicate phone numbers."""
        cursor = self.conn.cursor()
        cursor.execute("""
            UPDATE members 
            SET name = ?, phone = ?, group_id = ? 
            WHERE id = ?
        """, (name, phone, group_id, member_id))
        self.conn.commit()
        return True # Always return True since we allow any phone number

    def deactivate_member(self, member_id):
        """Sets a member to inactive (Soft Delete)."""
        cursor = self.conn.cursor()
        cursor.execute("UPDATE members SET is_active = 0 WHERE id = ?", (member_id,))
        self.conn.commit()    

    def reset_daily_progress(self, target_date):
        """Deletes all reading progress for the given date."""
        cursor = self.conn.cursor()
        cursor.execute("DELETE FROM daily_progress WHERE reading_date = ?", (target_date,))
        self.conn.commit()