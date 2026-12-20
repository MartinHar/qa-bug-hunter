from pricing import order_total


def test_sum():
    assert order_total([100, 250]) == 350


def test_voucher():
    assert order_total([500], voucher=200) == 300
