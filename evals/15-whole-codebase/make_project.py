"""Fill the eval 15 project with varied, correct code, so it's large enough to need splitting. Maintainer-only.

python3 make_project.py WORKDIR     Same output every time (fixed seed). The planted bugs are in fixture/, not here.
"""
import pathlib, random, sys

# name, arguments, docstring, body. {n} is a whole number from 2 to 40.
PARTS = {
    "payments": [
        ("split_evenly", "total, people", "Split `total` whole cents between `people` (1 or more). Earlier people get the leftover cents.", "share, extra = divmod(total, people)\nreturn [share + 1] * extra + [share] * (people - extra)"),
        ("capped_fee", "amount", "Return a fee of {n} percent of `amount` whole cents, rounded down, and at most {n}00 cents.", "return min({n}00, amount * {n} // 100)"),
        ("balance_after", "start, entries", "Return `start` plus every amount in `entries`. Amounts may be negative.", "balance = start\nfor entry in entries:\n    balance += entry\nreturn balance"),
        ("largest_payment", "payments", "Return the payment with the highest \"amount\", or None for an empty list. The first one wins a tie.", "best = None\nfor payment in payments:\n    if best is None or payment[\"amount\"] > best[\"amount\"]:\n        best = payment\nreturn best"),
        ("group_by_currency", "payments", "Return a dict from each \"currency\" to the sum of its \"amount\" values.", "totals = {{}}\nfor payment in payments:\n    currency = payment[\"currency\"]\n    totals[currency] = totals.get(currency, 0) + payment[\"amount\"]\nreturn totals"),
        ("is_overdue", "days_late", "Return True when an invoice is more than {n} days late.", "return days_late > {n}"),
        ("installments", "total", "Return {n} whole-cent installments that add up to `total`. The last one takes the remainder.", "part = total // {n}\nreturn [part] * ({n} - 1) + [total - part * ({n} - 1)]"),
        ("format_cents", "cents", "Format whole cents (0 or more) as \"12.05\".", "return f\"{{cents // 100}}.{{cents % 100:02}}\""),
    ],
    "catalog": [
        ("in_stock", "products", "Return the products whose \"stock\" is at least {n}. Their order doesn't change.", "return [product for product in products if product[\"stock\"] >= {n}]"),
        ("by_category", "products", "Group products by \"category\", keeping their order inside each group.", "groups = {{}}\nfor product in products:\n    groups.setdefault(product[\"category\"], []).append(product)\nreturn groups"),
        ("newest", "products", "Return at most {n} products, the highest \"added\" value first. Does not change `products`.", "ordered = sorted(products, key=lambda product: product[\"added\"], reverse=True)\nreturn ordered[:{n}]"),
        ("rows_of", "products", "Split products into rows of {n}. The last row may be shorter.", "rows = []\nfor start in range(0, len(products), {n}):\n    rows.append(products[start:start + {n}])\nreturn rows"),
        ("find_by_sku", "products, sku", "Return the first product with this \"sku\", or None.", "for product in products:\n    if product[\"sku\"] == sku:\n        return product\nreturn None"),
        ("average_rating", "ratings", "Return the mean of `ratings`, or None if there are none.", "if not ratings:\n    return None\nreturn sum(ratings) / len(ratings)"),
        ("missing_skus", "wanted, products", "Return the skus in `wanted` that no product has, in the order given.", "known = {{product[\"sku\"] for product in products}}\nreturn [sku for sku in wanted if sku not in known]"),
        ("shelf_number", "position", "Return the shelf, counted from 1, for a `position` counted from 0, with {n} places per shelf.", "return position // {n} + 1"),
    ],
    "text": [
        ("initials", "name", "Return the upper-case first letter of each word in `name`.", "return \"\".join(word[0].upper() for word in name.split())"),
        ("pad_code", "number", "Return a whole number of 0 or more as text, with zeros in front to make at least {n} digits.", "return str(number).zfill({n})"),
        ("word_count", "text", "Return how many words, separated by spaces or line breaks, `text` has.", "return len(text.split())"),
        ("first_line", "text", "Return the first line of `text`, without the line break. Empty text gives \"\".", "lines = text.splitlines()\nreturn lines[0] if lines else \"\""),
        ("wrap_words", "words", "Join words into lines of at most {n} words each. Returns a list of lines.", "lines = []\nfor start in range(0, len(words), {n}):\n    lines.append(\" \".join(words[start:start + {n}]))\nreturn lines"),
        ("strip_prefix", "label", "Remove \"v{n}-\" from the start of `label`, if it's there.", "prefix = \"v{n}-\"\nreturn label[len(prefix):] if label.startswith(prefix) else label"),
        ("count_vowels", "text", "Return how many of the letters a, e, i, o, u are in `text`, ignoring case.", "return sum(1 for letter in text.lower() if letter in \"aeiou\")"),
        ("join_list", "items", "Join texts as \"a, b and c\". One item gives itself, none gives \"\".", "if len(items) < 2:\n    return \"\".join(items)\nreturn \", \".join(items[:-1]) + \" and \" + items[-1]"),
    ],
}
WORDS = ("order store guest partner market report intake summary daily weekly archive mobile gift refill bulk season "
         "branch depot member vendor region").split()


def main(root):
    rng = random.Random(15)
    for part, kinds in PARTS.items():
        for word in WORDS:
            out = [f'"""{word.capitalize()} helpers for {part}."""']
            for kind in rng.sample(kinds, len(kinds)) + rng.sample(kinds, 4):
                name, args, doc, body = kind
                n = rng.randint(2, 40)
                full = f"{word}_{name}"
                if any(line.startswith(f"def {full}(") for line in out):
                    full += f"_{n}"
                out += ["", "", f"def {full}({args}):", f'    """{doc.format(n=n)}"""']
                out += ["    " + line for line in body.format(n=n).split("\n")]
            (pathlib.Path(root) / part / f"{word}.py").write_text("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
