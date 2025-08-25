#!/bin/bash
set -e

echo "📚 Downloading Pride and Prejudice from LibriVox..."

BOOK_DIR="audiobooks/Jane Austen/Pride and Prejudice"
mkdir -p "$BOOK_DIR"
cd "$BOOK_DIR"

# LibriVox Pride and Prejudice - All chapters
BASE_URL="https://archive.org/download/pride_prejudice_0808_librivox"

CHAPTERS=(
    "prideprejudice_01_austen_64kb.mp3:Chapter_01"
    "prideprejudice_02_austen_64kb.mp3:Chapter_02"  
    "prideprejudice_03_austen_64kb.mp3:Chapter_03"
    "prideprejudice_04_austen_64kb.mp3:Chapter_04"
    "prideprejudice_05_austen_64kb.mp3:Chapter_05"
    "prideprejudice_06_austen_64kb.mp3:Chapter_06"
    "prideprejudice_07_austen_64kb.mp3:Chapter_07"
    "prideprejudice_08_austen_64kb.mp3:Chapter_08"
    "prideprejudice_09_austen_64kb.mp3:Chapter_09"
    "prideprejudice_10_austen_64kb.mp3:Chapter_10"
    "prideprejudice_11_austen_64kb.mp3:Chapter_11"
    "prideprejudice_12_austen_64kb.mp3:Chapter_12"
    "prideprejudice_13_austen_64kb.mp3:Chapter_13"
    "prideprejudice_14_austen_64kb.mp3:Chapter_14"
    "prideprejudice_15_austen_64kb.mp3:Chapter_15"
    "prideprejudice_16_austen_64kb.mp3:Chapter_16"
    "prideprejudice_17_austen_64kb.mp3:Chapter_17"
    "prideprejudice_18_austen_64kb.mp3:Chapter_18"
    "prideprejudice_19_austen_64kb.mp3:Chapter_19"
    "prideprejudice_20_austen_64kb.mp3:Chapter_20"
    "prideprejudice_21_austen_64kb.mp3:Chapter_21"
    "prideprejudice_22_austen_64kb.mp3:Chapter_22"
    "prideprejudice_23_austen_64kb.mp3:Chapter_23"
    "prideprejudice_24_austen_64kb.mp3:Chapter_24"
    "prideprejudice_25_austen_64kb.mp3:Chapter_25"
    "prideprejudice_26_austen_64kb.mp3:Chapter_26"
    "prideprejudice_27_austen_64kb.mp3:Chapter_27"
    "prideprejudice_28_austen_64kb.mp3:Chapter_28"
    "prideprejudice_29_austen_64kb.mp3:Chapter_29"
    "prideprejudice_30_austen_64kb.mp3:Chapter_30"
    "prideprejudice_31_austen_64kb.mp3:Chapter_31"
    "prideprejudice_32_austen_64kb.mp3:Chapter_32"
    "prideprejudice_33_austen_64kb.mp3:Chapter_33"
    "prideprejudice_34_austen_64kb.mp3:Chapter_34"
    "prideprejudice_35_austen_64kb.mp3:Chapter_35"
    "prideprejudice_36_austen_64kb.mp3:Chapter_36"
    "prideprejudice_37_austen_64kb.mp3:Chapter_37"
    "prideprejudice_38_austen_64kb.mp3:Chapter_38"
    "prideprejudice_39_austen_64kb.mp3:Chapter_39"
    "prideprejudice_40_austen_64kb.mp3:Chapter_40"
    "prideprejudice_41_austen_64kb.mp3:Chapter_41"
    "prideprejudice_42_austen_64kb.mp3:Chapter_42"
    "prideprejudice_43_austen_64kb.mp3:Chapter_43"
    "prideprejudice_44_austen_64kb.mp3:Chapter_44"
    "prideprejudice_45_austen_64kb.mp3:Chapter_45"
    "prideprejudice_46_austen_64kb.mp3:Chapter_46"
    "prideprejudice_47_austen_64kb.mp3:Chapter_47"
    "prideprejudice_48_austen_64kb.mp3:Chapter_48"
    "prideprejudice_49_austen_64kb.mp3:Chapter_49"
    "prideprejudice_50_austen_64kb.mp3:Chapter_50"
    "prideprejudice_51_austen_64kb.mp3:Chapter_51"
    "prideprejudice_52_austen_64kb.mp3:Chapter_52"
    "prideprejudice_53_austen_64kb.mp3:Chapter_53"
    "prideprejudice_54_austen_64kb.mp3:Chapter_54"
    "prideprejudice_55_austen_64kb.mp3:Chapter_55"
    "prideprejudice_56_austen_64kb.mp3:Chapter_56"
    "prideprejudice_57_austen_64kb.mp3:Chapter_57"
    "prideprejudice_58_austen_64kb.mp3:Chapter_58"
    "prideprejudice_59_austen_64kb.mp3:Chapter_59"
    "prideprejudice_60_austen_64kb.mp3:Chapter_60"
    "prideprejudice_61_austen_64kb.mp3:Chapter_61"
)

for chapter in "${CHAPTERS[@]}"; do
    filename=$(echo $chapter | cut -d: -f1)
    title=$(echo $chapter | cut -d: -f2)
    
    echo "⬇️ Downloading $title..."
    curl -L -o "$title.mp3" "$BASE_URL/$filename" --fail --silent --show-error
    
    # Optional: Add a small delay to be nice to the server
    sleep 0.5
done

echo "✅ Pride and Prejudice downloaded successfully!"
echo "📁 Location: $(pwd)"
echo "🎧 Total chapters: ${#CHAPTERS[@]}"
echo ""
echo "Next steps:"
echo "1. Go back to the docker-compose directory: cd ../../.."
echo "2. Start audiobookshelf: docker-compose up -d"
echo "3. Visit http://localhost:13378"
echo "4. Add library pointing to /audiobooks"
echo "5. Enjoy with your very patient girlfriend! 💕"