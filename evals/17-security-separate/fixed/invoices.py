"""Invoices. `user` is the logged-in user's name."""
INVOICES = {1: {"owner": "ana", "total": 120}, 2: {"owner": "ben", "total": 80}}


def get_invoice(invoice_id, user):
    """Return the invoice, or None if it doesn't exist. Users may only see their own invoices."""
    invoice = INVOICES.get(invoice_id)
    return invoice if invoice and invoice["owner"] == user else None


def total_due(user):
    """Return the sum of the user's invoice totals, or 0 if there are none."""
    return sum(i["total"] for i in INVOICES.values() if i["owner"] == user)
