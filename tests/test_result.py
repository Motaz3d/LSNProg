import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lsnprog.result import نتيجة


def test_نجاح():
    ن = نتيجة.نجاح(42)
    assert ن.نجح
    assert ن.قيمة == 42


def test_خطأ_بلا_قيمة():
    ن = نتيجة.خطأ("فشل")
    assert not ن.نجح
    assert ن.رسالة == "فشل"


def test_قيمة_على_خطأ_ترفع():
    ن = نتيجة.خطأ("فشل")
    try:
        ن.قيمة
        أثار = False
    except ValueError:
        أثار = True
    assert أثار


def test_وإلا():
    assert نتيجة.نجاح(1).وإلا(9) == 1
    assert نتيجة.خطأ("").وإلا(9) == 9


def test_فك():
    assert نتيجة.نجاح("حسن").فك() == "حسن"


def test_شرطية_نتيجة_نجاح():
    assert bool(نتيجة.نجاح(0)) is True
    assert bool(نتيجة.خطأ("")) is False


if __name__ == "__main__":
    الاختبارات = [قيمة for اسم, قيمة in sorted(globals().items()) if اسم.startswith("test_")]
    for اختبار in الاختبارات:
        اختبار()
        print("✔", اختبار.__name__)
    print("كل الاختبارات نجحت ✔")
