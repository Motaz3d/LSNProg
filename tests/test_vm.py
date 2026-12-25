import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lsnprog.vm import آلة
from lsnprog import opcodes


def test_اشتقاق_ينفذ():
    م = آلة()
    ن = م.نفذ("اشتقاق", "سلطان")
    assert ن is not None
    assert ن["الجذر"] == "سلط"
    assert ن["اللاحقة"] == "ان"


def test_معنى_ينفذ():
    م = آلة()
    ن = م.نفذ("معنى", "يد")
    assert ن is not None
    assert any("القوة" in م for م in ن["المعاني"])


def test_استعلام_ينفذ():
    م = آلة()
    نتائج = م.نفذ("استعلام", "من يقطع فرعون")
    أسماء = [اسم for اسم, _, _ in نتائج]
    assert "موسى" in أسماء and "فرعون" in أسماء


def test_صورة_رمزية_تنفذ():
    م = آلة()
    صورة = م.نفذ("صورة", "سلطان")
    assert صورة is not None and "سلطان" in صورة


def test_تشغيل_برنامج_من_بت():
    م = آلة()
    بت = opcodes.برنامج([("اشتقاق", "سلطان"), ("استعلام", "من يقطع فرعون")])
    نتائج = م.تشغيل(بت)
    assert [ع for ع, _ in نتائج] == ["اشتقاق", "استعلام"]
    assert نتائج[0][1]["الجذر"] == "سلط"
    أسماء = [اسم for اسم, _, _ in نتائج[1][1]]
    assert "موسى" in أسماء


def test_تعلم_جذر_ينفذ():
    م = آلة()
    قبل = [اسم for اسم, _, _ in م.الشبكة.استعلام("ما معنى نجم")]
    assert "نجم" not in قبل
    نتيجة = م.نفذ("تعلم_جذر", "نجم النجم والظهور")
    assert "نجم" in نتيجة
    بعد = [اسم for اسم, _, _ in م.الشبكة.استعلام("ما معنى نجم")]
    assert "نجم" in بعد


def test_تعلم_رابط_ينفذ():
    م = آلة()
    نتيجة = م.نفذ("تعلم_رابط", "نجم في السماء")
    assert "نجم" in نتيجة and "السماء" in نتيجة


def test_عملية_غير_معروفة_ترفع_خطأ():
    م = آلة()
    try:
        م.نفذ("غير_موجودة", "علم")
        أثار = False
    except ValueError:
        أثار = True
    assert أثار


if __name__ == "__main__":
    الاختبارات = [قيمة for اسم, قيمة in sorted(globals().items()) if اسم.startswith("test_")]
    for اختبار in الاختبارات:
        اختبار()
        print("✔", اختبار.__name__)
    print("كل الاختبارات نجحت ✔")
