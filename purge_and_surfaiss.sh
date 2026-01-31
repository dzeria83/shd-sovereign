#!/bin/bash
# SHD PURGE & SURFAISS INITIALIZATION

echo "🧹 Starting Total System Purge..."

# 1. წაშალე Zig-ის და კომპილაციის ნაგავი
rm -rf .zig-cache zig-out
rm -f *.o *.s *.bin *.sh main_bin shd_prime* shd.log

# 2. წაშალე abyss-ის შიგნით არსებული დროებითი ფაილები
find abyss -name "*.s" -type f -delete
find abyss -name "*.o" -type f -delete
find abyss -name "ახალი ფაილი*" -type f -delete

# 3. Surfaiss-ის სტრუქტურის შექმნა
mkdir -p surfaiss/src
mkdir -p surfaiss/bin

# 4. გადაიტანე კონფიგურაცია
if [ -f "shd.conf" ]; then
    mv shd.conf surfaiss/
fi

# 5. Abyss-ის დალუქვა (წაართვი ჩაწერის უფლება)
chmod -R 555 abyss

echo "✅ Abyss is Frozen. Surfaiss is Active."
echo "🚀 Use 'shd build' inside surfaiss/src"

