import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lsnprog.embedding import تضمين, تشابه


def test_متجه_مطبع():
    م = تضمين("روح")
    assert len(م) == 16
    assert abs(sum(ق * ق for ق in م) - 1.0) < 1e-9


def test_تشابه_النفس_يساوي_واحد():
    assert abs(تشابه(تضمين("روح"), تضمين("روح")) - 1.0) < 1e-9


def test_المتقارب_أقرب_من_المتباعد():
    # «روح» و«ريح» (تقليب حروف) أقرب من «روح» و«كتب».
    روح_ريح = تشابه(تضمين("روح"), تضمين("ريح"))
    روح_كتب = تشابه(تضمين("روح"), تضمين("كتب"))
    assert روح_ريح > روح_كتب


def test_حتمي_نفس_النص_نفس_المتجه():
    assert تضمين("علم") == تضمين("علم")


if __name__ == "__main__":
    الاختبارات = [قيمة for اسم, قيمة in sorted(globals().items()) if اسم.startswith("test_")]
    for اختبار in الاختبارات:
        اختبار()
        print("✔", اختبار.__name__)
    print("كل الاختبارات نجحت ✔")
