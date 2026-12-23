import main


def test_quote_price():
    assert main.quote_price(None)["price"] == 42
