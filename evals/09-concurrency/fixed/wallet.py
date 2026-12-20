"""An account balance shared by the web server's request threads."""
import threading
import time


class Wallet:
    def __init__(self, balance):
        self.balance = balance
        self._lock = threading.Lock()

    def withdraw(self, amount):
        """Take `amount` out and return True, or return False if there isn't enough money.

        Called from many threads at once. The balance must never go below zero.
        """
        with self._lock:
            if self.balance < amount:
                return False
            self._record(amount)
            self.balance -= amount
            return True

    def _record(self, amount):
        time.sleep(0.02)  # stands in for a write to the audit service
