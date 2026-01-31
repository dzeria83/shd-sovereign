#!/bin/bash
# 1. იზოლაცია - ვქმნით სატესტო შარდს
echo "TX_L1|TO:tester|AMT:777|TS:$(date +%s%N)" > shard_test_999.bin

# 2. ხელოვნური დაზიანება (Corruption)
# ვცვლით პირველ 4 ბაიტს შემთხვევითი ნაგვით
head -c 4 /dev/urandom > shard_test_999.bin

echo "[TEST] Shard shard_test_999.bin corrupted."
