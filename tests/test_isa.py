import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lsnprog import isa
from lsnprog.result import نتيجة


def test_العمليات_مغطاة():
    assert set(isa.العمليات) == {
        "توقف", "تفعيل", "ربط", "انتشار", "استعلام",
        "تعلّم", "تضمين", "سياق", "صورة",
    }


def test_تعليمة_ثابتة_16_بت():
    ب = isa.تعليمة("تفعيل", 5)
    assert len(ب) == 16


def test_تعليمة_وفك_تعليمة():
    for عملية in isa.العمليات:
        ب = isa.تعليمة(عملية, 7)
        ن = isa.فك_تعليمة(ب)
        assert isinstance(ن, نتيجة) and ن.نجح
        assert ن.قيمة == (عملية, 7)


def test_عملية_غير_معروفة_ترفع():
    try:
        isa.تعليمة("غير_موجودة", 0)
        أثار = False
    except ValueError:
        أثار = True
    assert أثار


def test_معامل_خارج_النطاق_يرفع():
    try:
        isa.تعليمة("تفعيل", 1 << 12)
        أثار = False
    except ValueError:
        أثار = True
    assert أثار


def test_فك_رمز_غير_معروف_يرجع_خطأ():
    ن = isa.فك_تعليمة("1111" + "0" * 12)  # 0xF غير معروف
    assert isinstance(ن, نتيجة) and not ن.نجح


def test_فك_طول_خاطئ_يرجع_خطأ():
    ن = isa.فك_تعليمة("101")
    assert isinstance(ن, نتيجة) and not ن.نجح


if __name__ == "__main__":
    الاختبارات = [قيمة for اسم, قيمة in sorted(globals().items()) if اسم.startswith("test_")]
    for اختبار in الاختبارات:
        اختبار()
        print("✔", اختبار.__name__)
    print("كل الاختبارات نجحت ✔")
