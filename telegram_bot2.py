import logging
from datetime import date
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup , ReplyKeyboardMarkup, ReplyKeyboardRemove
from telegram.ext import Application, CommandHandler, CallbackQueryHandler, ContextTypes , MessageHandler, filters
from datetime import date
from hijri_converter import Gregorian # To match your backend

# Import your existing database class
from database.database import KhatmaDB

# --- CONFIGURATION ---
TOKEN = "8759333059:AAFKhNwEUZIfAgFbjEylYwPWhkJEHAYFSgk"
#MY_TELEGRAM_ID = 5714161945  # Replace with your ID from Step 3
# Add your ID and your friend's ID to this list
AUTHORIZED_USERS = [5714161945, 1590189465,5830127735,8755397648,6902891541,1205477699,6556600554,8314331892,7908368962,1390337370,8754633521,6922826920,8764659653]

# Initialize DB
db = KhatmaDB()

# Enable logging to see errors in the console
logging.basicConfig(format='%(asctime)s - %(name)s - %(levelname)s - %(message)s', level=logging.INFO)


# --- CONFIGURATION ---
 

def check_auth(update: Update) -> bool:
    """Check if the user is in the authorized list."""
    user_id = update.effective_user.id
    return user_id in AUTHORIZED_USERS

#def check_auth(update: Update) -> bool:
   # """Security check to ensure only YOU can use the bot."""
   # user_id = update.effective_user.id
   # return user_id == MY_TELEGRAM_ID

async def start_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Shows the main menu at the bottom of the screen."""
    if not check_auth(update):
        return

    # These buttons will stay at the bottom of the phone screen
    keyboard = [
        ["📝 تسجيل الورد اليومي"],
        ["📊 عرض تقرير الواتساب"],
        ["⏳ الغياب"]
    ]
    
    # is_persistent=True keeps it there even after clicking
    # resize_keyboard=True makes the buttons smaller/nicer on mobile
    reply_markup = ReplyKeyboardMarkup(keyboard, resize_keyboard=True, is_persistent=True)
    
    await update.message.reply_text(
        "أهلاً بك. القائمة الدائمة مفعلة الآن في الأسفل:", 
        reply_markup=reply_markup
    )

async def send_late_members_report(update: Update, context: ContextTypes.DEFAULT_TYPE):
    target_msg = update.message if update.message else update.callback_query.message
    today = date.today().isoformat()
    cursor = db.conn.cursor()

    # 1. Get rotation data
    cursor.execute("SELECT value FROM settings WHERE key='start_date'")
    start_date = date.fromisoformat(cursor.fetchone()[0])
    days_passed = (date.today() - start_date).days

    # 2. Fetch all late members (Excluding Stars ⭐)
    cursor.execute("""
        SELECT m.name, m.group_id
        FROM members m
        LEFT JOIN daily_progress dp ON m.id = dp.member_id AND dp.reading_date = ?
        WHERE m.is_active = 1 
          AND (dp.status IS NULL OR dp.status = 0)
          AND m.name NOT LIKE '%⭐%'
    """, (today,))
    
    raw_late_list = cursor.fetchall()

    if not raw_late_list:
        await context.bot.send_message(chat_id=target_msg.chat_id, text="✅ ما شاء الله، الجميع أكمل القراءة اليوم!")
        return

    # 3. Calculate today's Juz for each member and store in a new list
    processed_list = []
    for name, group_id in raw_late_list:
        # Calculate Juz based on rotation formula
        current_juz = ((group_id - 1 + days_passed) % 30) + 1
        processed_list.append({
            "juz": current_juz,
            "name": name
        })

    # 4. SORT the list by Juz number (1 to 30)
    processed_list.sort(key=lambda x: x['juz'])

    # 5. Build the message
    report = ["<b>⏳ أسماء من لم يكملوا القراءة حتى الان:</b>\n"]
    
    for item in processed_list:
        juz_str = str(item['juz']).zfill(2)
        report.append(f"• <b>جزء {juz_str}</b>: {item['name']}")

    report.append(f"\n<b>الإجمالي: {len(processed_list)} عضو</b>")

    await context.bot.send_message(
        chat_id=target_msg.chat_id, 
        text="\n".join(report), 
        parse_mode='HTML'
    )



async def send_whatsapp_report(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """The actual logic to build and send the report."""
    # Use 'message' if it's a text command, or 'callback_query.message' if it's a button
    target_msg = update.message if update.message else update.callback_query.message
    today = date.today().isoformat()
    cursor = db.conn.cursor()

    # --- 1. Get Dynamic Data ---
    cursor.execute("SELECT value FROM settings WHERE key='start_date'")
    start_date_str = cursor.fetchone()[0]
    cursor.execute("SELECT value FROM settings WHERE key='base_khatma_count'")
    base_count = int(cursor.fetchone()[0])
    
    today_date = date.today()
    days_passed = (today_date - date.fromisoformat(start_date_str)).days
    khatma_num = base_count + days_passed

    # --- 2. Get Hijri Date (Fixed for hijridate) ---
    from hijridate import Gregorian
    hj = Gregorian.fromdate(today_date).to_hijri()
    hijri_str = f"{hj.day} {hj.month_name()} {hj.year}"

    # --- 3. Arabic Day Name ---
    days_ar = {"Monday": "الاثنين", "Tuesday": "الثلاثاء", "Wednesday": "الأربعاء",
               "Thursday": "الخميس", "Friday": "الجمعة", "Saturday": "السبت", "Sunday": "الأحد"}
    day_name = days_ar[today_date.strftime("%A")]

    # --- 4. Build Message Header ---
    msg = [
        "<b>═📖🕋﷽🕋📖═</b>",
        f"<b>{day_name} {hijri_str}</b>",
        f"    <b>الموافق {today_date.strftime('%Y-%m-%d')}</b>",
        "     📖 <b>الورد  اليومي</b>📖",
        f"            <b>الختمة ({khatma_num})</b>",
        "    🤲🕋🕋🕋🕋🕋🕋🤲\n"
    ]

    # --- 5. Build Juz Lines (NO juz_num column used here) ---
    for juz_num in range(1, 31):
        target_group_id = ((juz_num - 1 - days_passed) % 30) + 1
        
        # We only filter by member_id and reading_date
        cursor.execute("""
            SELECT 
                COUNT(m.id) as total,
                SUM(CASE WHEN dp.status = 1 THEN 1 ELSE 0 END) as finished
            FROM members m
            LEFT JOIN daily_progress dp ON m.id = dp.member_id AND dp.reading_date = ?
            WHERE m.group_id = ? AND m.is_active = 1
        """, (today, target_group_id))
        
        row = cursor.fetchone()
        total, finished = (row[0] or 0), (row[1] or 0)

        if total > 0:
            juz_str = str(juz_num).zfill(2)
            msg.append(f"<b>{juz_str}</b>" + ("✅" * finished) + ("⭕" * (total - finished)))

    # --- 6. Footer ---
    msg.extend([
        "\n<b>ـ ــــــ ــــــــ ـــــــــ ـ</b>",
        "<b>📿🕋🕋🕋🕋🕋📿</b>",
        "<b>⭕ اجزاء تنتظر  التبليغ</b>",
        "<b>✅ اجزاء تمت قراءتها</b>",
        "<b>تقبل الله منا ومنكم صالح الأعمال 🤲🏻</b>",
        "\n<b>ـــــــــــــــــــــــ</b>",
        "<b>اللهم اجعلنا من أهل القرآن الذين هم أهلك وخاصتك 🤍🌙</b>"
    ])

    final_report = "\n".join(msg)

    await context.bot.send_message(
        chat_id=target_msg.chat_id,
        text=final_report,
        parse_mode='HTML'
    )
    
async def handle_message(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handles the text buttons from the bottom menu."""
    if not check_auth(update): return
    
    text = update.message.text

    if text == "📝 تسجيل الورد اليومي":
        # We still use Inline buttons for the 1-30 grid because 
        # putting 30 buttons in the bottom menu is too messy.
        keyboard = []
        for i in range(1, 31, 5):
            row = [InlineKeyboardButton(str(j), callback_data=f"juz_{j}") for j in range(i, i+5)]
            keyboard.append(row)
        
        await update.message.reply_text("اختر الجزء:", reply_markup=InlineKeyboardMarkup(keyboard))

    elif text == "📊 عرض تقرير الواتساب":
        # CALL THE NEW FUNCTION HERE
        await send_whatsapp_report(update, context)

    elif text == "⏳ الغياب":
        await send_late_members_report(update, context)
        

async def handle_callbacks(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handles all button clicks."""
    query = update.callback_query
    data = query.data
    today = date.today().isoformat()
    cursor = db.conn.cursor()

    # 1. Show the 30 Juz Grid
    if data == "menu_check" or data == "back_to_grid":
        keyboard = []
        for i in range(1, 31, 5):
            row = [InlineKeyboardButton(str(j), callback_data=f"juz_{j}") for j in range(i, i+5)]
            keyboard.append(row)
        keyboard.append([InlineKeyboardButton("🔙 عودة للقائمة الرئيسية", callback_data="back_to_main")])
        
        await query.edit_message_text("اختر الجزء الذي تريد تسجيله:", reply_markup=InlineKeyboardMarkup(keyboard))

    # 2. Back to Main Menu
    elif data == "back_to_main":
        keyboard = [
            [InlineKeyboardButton("📝 تسجيل الورد اليومي", callback_data="menu_check")],
            [InlineKeyboardButton("📊 عرض تقرير الواتساب", callback_data="menu_report")]
        ]
        await query.edit_message_text("القائمة الرئيسية:", reply_markup=InlineKeyboardMarkup(keyboard))

    # 3. User clicked a specific Juz -> Show Members
    elif data.startswith("juz_"):
        juz_num = int(data.split("_")[1])
        
        # --- Your Dynamic Rotation Logic ---
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        ref_date = date.fromisoformat(cursor.fetchone()[0])
        days_passed = (date.today() - ref_date).days
        target_group_id = ((juz_num - 1 - days_passed) % 30) + 1

        # Fetch members for this group today
        cursor.execute("""
            SELECT m.id, m.name, 
                   (SELECT status FROM daily_progress WHERE member_id = m.id AND reading_date = ?)
            FROM members m WHERE m.group_id = ? AND m.is_active = 1
        """, (today, target_group_id))
        
        buttons = []
        members_data = cursor.fetchall()
        
        if not members_data:
            buttons.append([InlineKeyboardButton("لا يوجد أعضاء في هذا الجزء", callback_data="ignore")])
        else:
            for m_id, name, status in members_data:
                icon = "✅" if status == 1 else "⭕"
                current_status = status if status is not None else 0
                buttons.append([InlineKeyboardButton(f"{icon} {name}", callback_data=f"toggle_{m_id}_{juz_num}_{current_status}")])
        
        buttons.append([InlineKeyboardButton("🔙 عودة للجزاء", callback_data="back_to_grid")])
        await query.edit_message_text(f"متابعة الجزء {juz_num}:", reply_markup=InlineKeyboardMarkup(buttons))

    # 4. User clicked a Member -> Toggle Status
    elif data.startswith("toggle_"):
        _, m_id, juz_num_str, current_status = data.split("_")
        juz_num = int(juz_num_str)
        new_status = 1 if int(current_status) == 0 else 0
        
        # 1. Update the Database
        db.mark_progress(int(m_id), juz_num, new_status)
        
        # 2. Recalculate which group we are looking at (to refresh the screen)
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        ref_date = date.fromisoformat(cursor.fetchone()[0])
        days_passed = (date.today() - ref_date).days
        target_group_id = ((juz_num - 1 - days_passed) % 30) + 1

        # 3. Fetch the updated status for all members in this Juz today
        cursor.execute("""
            SELECT m.id, m.name, 
                   (SELECT status FROM daily_progress WHERE member_id = m.id AND reading_date = ?)
            FROM members m WHERE m.group_id = ? AND m.is_active = 1
        """, (today, target_group_id))
        
        # 4. Rebuild the buttons with the new ✅ or ⭕
        buttons = []
        for row_m_id, name, status in cursor.fetchall():
            icon = "✅" if status == 1 else "⭕"
            current_status_val = status if status is not None else 0
            buttons.append([InlineKeyboardButton(f"{icon} {name}", callback_data=f"toggle_{row_m_id}_{juz_num}_{current_status_val}")])
        
        buttons.append([InlineKeyboardButton("🔙 عودة للجزاء", callback_data="back_to_grid")])
        
        # 5. Update only the keyboard (this makes the UI feel lightning fast)
        await query.edit_message_reply_markup(reply_markup=InlineKeyboardMarkup(buttons))

   # 5. Generate WhatsApp Report (Exact same style as PC App)
    elif data == "menu_report":
        await query.answer("جاري تجهيز التقرير...", show_alert=False)
        
        # --- 1. Get Dynamic Data ---
        cursor.execute("SELECT value FROM settings WHERE key='start_date'")
        start_date_str = cursor.fetchone()[0]
        cursor.execute("SELECT value FROM settings WHERE key='base_khatma_count'")
        base_count = int(cursor.fetchone()[0])
        
        today_date = date.today()
        days_passed = (today_date - date.fromisoformat(start_date_str)).days
        khatma_num = base_count + days_passed

        # --- 2. Get Hijri Date (Matches your update_hijri_date) ---
        hj = Gregorian(today_date.year, today_date.month, today_date.day).to_hijri()
        hijri_str = f"{hj.day} {hj.month_name('ar')} {hj.year}"

        # --- 3. Arabic Day Name ---
        days_ar = {
            "Monday": "الاثنين", "Tuesday": "الثلاثاء", "Wednesday": "الأربعاء",
            "Thursday": "الخميس", "Friday": "الجمعة", "Saturday": "السبت", "Sunday": "الأحد"
        }
        day_name = days_ar[today_date.strftime("%A")]

        # --- 4. Build the Message Header (Exact Decoration) ---
        msg = [
            "*═📖🕋﷽🕋📖═*",
            f"*{day_name} {hijri_str}*",
            f"    *الموافق {today_date.strftime('%Y-%m-%d')}*",
            "     📖 *الورد  اليومي*📖",
            f"            *الختمة ({khatma_num})*",
            "    🤲🕋🕋🕋🕋🕋🕋🤲\n"
        ]

        # --- 5. Build Juz Lines (Dynamic Rotation) ---
        for juz_num in range(1, 31):
            # Calculate which group is reading this Juz today
            target_group_id = ((juz_num - 1 - days_passed) % 30) + 1
            
            cursor.execute("""
                SELECT 
                    COUNT(m.id) as total,
                    SUM(CASE WHEN dp.status = 1 THEN 1 ELSE 0 END) as finished
                FROM members m
                LEFT JOIN daily_progress dp ON m.id = dp.member_id AND dp.reading_date = ?
                WHERE m.group_id = ? AND m.is_active = 1
            """, (today, target_group_id))
            
            row = cursor.fetchone()
            total = row[0] if row[0] else 0
            finished = row[1] if row[1] else 0

            if total > 0:
                juz_str = str(juz_num).zfill(2)
                checks = "✅" * finished
                remaining = "⭕" * (total - finished)
                msg.append(f"{juz_str}{checks}{remaining}")

        # --- 6. Footer (Exact Decoration) ---
        msg.extend([
            "\n*ـ ــــــ ــــــــ ـــــــــ ـ*",
            "*📿🕋🕋🕋🕋🕋📿*",
            "⭕ *اجزاء تنتظر  التبليغ*",
            "✅ *اجزاء تمت قراءتها*",
            "*تقبل الله منا ومنكم صالح الأعمال* 🤲🏻",
            "\n*ـــــــــــــــــــــــ*",
            "*اللهم اجعلنا من أهل القرآن الذين هم أهلك وخاصتك* 🤍🌙"
        ])

        final_report = "\n".join(msg)

        # Send as a clean, copyable message
        await context.bot.send_message(
            chat_id=query.message.chat_id,
            text=final_report,
            parse_mode='Markdown'
        )

def main():
    app = Application.builder().token(TOKEN).build()
    
    app.add_handler(CommandHandler("start", start_command))
    
    # Add this line to handle the bottom menu clicks
    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, handle_message))
    
    app.add_handler(CallbackQueryHandler(handle_callbacks))
    
    print("Bot is running with persistent bottom menu!")
    app.run_polling()

if __name__ == "__main__":
    main()
