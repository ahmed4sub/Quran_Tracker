from database.database import KhatmaDB

def migrate_data():
    db = KhatmaDB()
    cursor = db.conn.cursor()

    members_to_add = [

        # Group 1
        {"name": "د. الحاج العتيق", "phone": "-", "group": 1},
        {"name": "محمد الصادق", "phone": "-", "group": 1},
        {"name": "عثمان المصري", "phone": "-", "group": 1},
        {"name": "م.ابراهيم علي", "phone": "-", "group": 1},
        {"name": "الحبر معتز", "phone": "-", "group": 1},

        # Group 2
        {"name": "المنير السماني", "phone": "-", "group": 2},
        {"name": "محمد مزمل", "phone": "-", "group": 2},
        {"name": "محمد الشريف", "phone": "-", "group": 2},
        {"name": "ابراهيم م.الحبر", "phone": "-", "group": 2},
        {"name": "احمد الخليفة", "phone": "-", "group": 2},

        # Group 3
        {"name": "محمد حسن", "phone": "-", "group": 3},
        {"name": "السر الصديق", "phone": "-", "group": 3},
        {"name": "بكري محمود", "phone": "-", "group": 3},
        {"name": "أحمد عادل أحمد", "phone": "-", "group": 3},
        {"name": "الأمين ع.القادر", "phone": "-", "group": 3},

        # Group 4
        {"name": "أم عبد القادر", "phone": "-", "group": 4},
        {"name": "أبوبكر بدر الدين", "phone": "-", "group": 4},
        {"name": "سيف م.نور", "phone": "-", "group": 4},
        {"name": "ع.المنعم مصطفى", "phone": "-", "group": 4},
        {"name": "بابكر عثمان ش.", "phone": "-", "group": 4},

        # Group 5
        {"name": "د. المكاشفي", "phone": "-", "group": 5},
        {"name": "جمال ميرغني", "phone": "-", "group": 5},
        {"name": "ع.المنعم الهادي", "phone": "-", "group": 5},
        {"name": "أبوبكر بشرى", "phone": "-", "group": 5},
        {"name": "محمد التجاني", "phone": "-", "group": 5},

        # Group 6
        {"name": "د. معاوية", "phone": "-", "group": 6},
        {"name": "عبد الملك التوم", "phone": "-", "group": 6},
        {"name": "صلاح عثمان", "phone": "-", "group": 6},
        {"name": "مجتبى م.الحاج", "phone": "-", "group": 6},
        {"name": "عبد القادر الحسين", "phone": "-", "group": 6},

        # Group 7
        {"name": "محمد رفعت", "phone": "-", "group": 7},
        {"name": "عبد الرحمن ع.مقبول", "phone": "-", "group": 7},
        {"name": "أواب اسحاق", "phone": "-", "group": 7},
        {"name": "كوكب فتح الرحمن", "phone": "-", "group": 7},
        {"name": "مناهل الرشيد", "phone": "-", "group": 7},

        # Group 8
        {"name": "الخير حمد", "phone": "-", "group": 8},
        {"name": "حمد محكر", "phone": "-", "group": 8},
        {"name": "مصطفى جمال", "phone": "-", "group": 8},
        {"name": "محمد ع.الوهاب", "phone": "-", "group": 8},
        {"name": "شيخ أحمد البدوي", "phone": "-", "group": 8},

        # Group 9
        {"name": "محمد بشرى", "phone": "-", "group": 9},
        {"name": "أيمن الصادق", "phone": "-", "group": 9},
        {"name": "ناصر حسب الرسول", "phone": "-", "group": 9},
        {"name": "بابكر الصادق", "phone": "-", "group": 9},
        {"name": "مبارك م. الحسن", "phone": "-", "group": 9},

        # Group 10
        {"name": "عبد القادر عبد العال", "phone": "-", "group": 10},
        {"name": "عكرمة عثمان", "phone": "-", "group": 10},
        {"name": "صالح أحمد لقمان", "phone": "-", "group": 10},
        {"name": "انعام الخير", "phone": "-", "group": 10},
        {"name": "مصعب عثمان", "phone": "-", "group": 10},

        # Group 11
        {"name": "ع.العال ع.القادر", "phone": "-", "group": 11},
        {"name": "أبوعبيدة الصادق", "phone": "-", "group": 11},
        {"name": "معاوية حامد", "phone": "-", "group": 11},
        {"name": "حسن ع الهادي", "phone": "-", "group": 11},
        {"name": "البدوي أحمد", "phone": "-", "group": 11},

        # Group 12
        {"name": "جعفر م.دفع الله", "phone": "-", "group": 12},
        {"name": "أحمد فتح الرحمن", "phone": "-", "group": 12},
        {"name": "محمد ع.الهادي", "phone": "-", "group": 12},
        {"name": "يوسف الدافعابي", "phone": "-", "group": 12},
        {"name": "محمد ميرغني", "phone": "-", "group": 12},

        # Group 13
        {"name": "محمد عوض الله", "phone": "-", "group": 13},
        {"name": "عوض الله جمال", "phone": "-", "group": 13},
        {"name": "حسن عبد الوهاب", "phone": "-", "group": 13},
        {"name": "زرقة", "phone": "-", "group": 13},
        {"name": "آمن ع.الرحيم", "phone": "-", "group": 13},

        # Group 14
        {"name": "أ. رباب ع الصمد", "phone": "-", "group": 14},
        {"name": "مصطفى الصادق", "phone": "-", "group": 14},
        {"name": "محمد كباشي الحاج", "phone": "-", "group": 14},
        {"name": "أنس عمر", "phone": "-", "group": 14},
        {"name": "سمية مصطفى", "phone": "-", "group": 14},

        # Group 15
        {"name": "د. بدر الدين", "phone": "-", "group": 15},
        {"name": "ابراهيم حسن", "phone": "-", "group": 15},
        {"name": "أحمد معاوية", "phone": "-", "group": 15},
        {"name": "محمد عبد الله", "phone": "-", "group": 15},
        {"name": "كباشي المبارك", "phone": "-", "group": 15},

        # Group 16
        {"name": "عصام عبد الله", "phone": "-", "group": 16},
        {"name": "طلحة فتح الرحمن", "phone": "-", "group": 16},
        {"name": "أنس خير الله", "phone": "-", "group": 16},
        {"name": "حسن جعفر", "phone": "-", "group": 16},
        {"name": "اسماء م. نور", "phone": "-", "group": 16},

        # Group 17
        {"name": "عبد الكريم السماني", "phone": "-", "group": 17},
        {"name": "محجوب م.عثمان", "phone": "-", "group": 17},
        {"name": "الخير حسن", "phone": "-", "group": 17},
        {"name": "عبد الله الصادق", "phone": "-", "group": 17},
        {"name": "منال النور", "phone": "-", "group": 17},

        # Group 18
        {"name": "ريان ناصر", "phone": "-", "group": 18},
        {"name": "حسن فتح الرحمن", "phone": "-", "group": 18},
        {"name": "طارق س.الأمين", "phone": "-", "group": 18},
        {"name": "الريح الشريف", "phone": "-", "group": 18},
        {"name": "الريح عبد الله", "phone": "-", "group": 18},

        # Group 19
        {"name": "عمر باشري", "phone": "-", "group": 19},
        {"name": "ع.العزيز بدر", "phone": "-", "group": 19},
        {"name": "ع.المطلب سيف", "phone": "-", "group": 19},
        {"name": "تنزيل خالد", "phone": "-", "group": 19},
        {"name": "عبد القادرع. الوهاب", "phone": "-", "group": 19},

        # Group 20
        {"name": "حافظ عبد المحمود", "phone": "-", "group": 20},
        {"name": "طارق يوسف", "phone": "-", "group": 20},
        {"name": "حمد محكر", "phone": "-", "group": 20},
        {"name": "أواب م. الحبر", "phone": "-", "group": 20},
        {"name": "سماح م. حسن", "phone": "-", "group": 20},

        # Group 21
        {"name": "سيف الدين نور الدائم", "phone": "-", "group": 21},
        {"name": "عماد م.عثمان", "phone": "-", "group": 21},
        {"name": "مزمل ع.الوهاب", "phone": "-", "group": 21},
        {"name": "صلاح الطيب", "phone": "-", "group": 21},
        {"name": "آمنة الزبير", "phone": "-", "group": 21},

        # Group 22
        {"name": "رفعت ع.العزيز", "phone": "-", "group": 22},
        {"name": "صلاح الصادق", "phone": "-", "group": 22},
        {"name": "فاطمة بدرالدين", "phone": "-", "group": 22},
        {"name": "الصادق سليمان", "phone": "-", "group": 22},
        {"name": "محاسن م. عثمان", "phone": "-", "group": 22},

        # Group 23
        {"name": "الخير حمد", "phone": "-", "group": 23},
        {"name": "م. محمد مكي", "phone": "-", "group": 23},
        {"name": "حمزة الكباشي", "phone": "-", "group": 23},
        {"name": "المكاشفي ابراهيم", "phone": "-", "group": 23},
        {"name": "سلمى م. نور", "phone": "-", "group": 23},

        # Group 24
        {"name": "الرشيد م.دفع الله", "phone": "-", "group": 24},
        {"name": "بابكر الصادق", "phone": "-", "group": 24},
        {"name": "عمر رفعت", "phone": "-", "group": 24},
        {"name": "حسن سالم", "phone": "-", "group": 24},
        {"name": "عمر مصطفى", "phone": "-", "group": 24},

        # Group 25
        {"name": "أ. عبد العظيم", "phone": "-", "group": 25},
        {"name": "أنس المنصور", "phone": "-", "group": 25},
        {"name": "عبد الرحيم قوس", "phone": "-", "group": 25},
        {"name": "عمر ح.الحاج", "phone": "-", "group": 25},
        {"name": "عبد العليم ف.الرحمن", "phone": "-", "group": 25},

        # Group 26
        {"name": "عبد العال", "phone": "-", "group": 26},
        {"name": "ليلى فتح الرحمن", "phone": "-", "group": 26},
        {"name": "فيصل ع.اللطيف", "phone": "-", "group": 26},
        {"name": "محمد اسحق", "phone": "-", "group": 26},
        {"name": "أحمد شمس", "phone": "-", "group": 26},

        # Group 27
        {"name": "جعفر محمد", "phone": "-", "group": 27},
        {"name": "خالد محجوب", "phone": "-", "group": 27},
        {"name": "أسامة صديق", "phone": "-", "group": 27},
        {"name": "محمد سيف", "phone": "-", "group": 27},
        {"name": "ف. الرحمن حسن", "phone": "-", "group": 27},

        # Group 28
        {"name": "متوكل فتح الرحمن", "phone": "-", "group": 28},
        {"name": "عثمان م. يوسف", "phone": "-", "group": 28},
        {"name": "عبد السلام أبكر", "phone": "-", "group": 28},
        {"name": "أ. زحل", "phone": "-", "group": 28},
        {"name": "د. علاء زكريا", "phone": "-", "group": 28},

        # Group 29
        {"name": "فيصل حسن ابوشيبة", "phone": "-", "group": 29},
        {"name": "م. فتح الرحمن", "phone": "-", "group": 29},
        {"name": "زاهر محمود", "phone": "-", "group": 29},
        {"name": "محمد محجوب", "phone": "-", "group": 29},
        {"name": "عمر المكاشفي", "phone": "-", "group": 29},

        # Group 30
        {"name": "محمد بدر الدين", "phone": "-", "group": 30},
        {"name": "د. محمد ود الريح", "phone": "-", "group": 30},
        {"name": "تالية", "phone": "-", "group": 30},
        {"name": "محمد حسن عبد الجليل", "phone": "-", "group": 30},
        {"name": "الرشيد الحاج", "phone": "-", "group": 30},
    ]

    print(f"Starting import of {len(members_to_add)} members...")

    for member in members_to_add:
        try:
            cursor.execute(
                "INSERT INTO members (name, phone, group_id, is_active) VALUES (?, ?, ?, 1)",
                (member["name"], member["phone"], member["group"])
            )
        except Exception as e:
            print(f"Error adding {member['name']}: {e}")

    db.conn.commit()
    print("Import completed successfully!")

if __name__ == "__main__":
    migrate_data()