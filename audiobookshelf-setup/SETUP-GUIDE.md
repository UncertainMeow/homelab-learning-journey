# 📚 Audiobookshelf Setup - Pride and Prejudice Edition

*Operation: Impress the Patient Girlfriend*

## Quick Setup (5 Minutes to Glory)

### Step 1: Create Directory Structure
```bash
cd homelab-learning-journey/audiobookshelf-setup
mkdir -p audiobooks/Jane\ Austen/Pride\ and\ Prejudice
mkdir -p data/config data/metadata podcasts
mkdir -p filebrowser
```

### Step 2: Start the Services
```bash
docker-compose up -d
```

### Step 3: Get Pride and Prejudice (Free & Legal!)

**Option A: LibriVox (Free Public Domain Audiobooks)**
```bash
# Download the complete audiobook from LibriVox
cd "audiobooks/Jane Austen/Pride and Prejudice"

# Method 1: Direct download (if you have wget/curl)
wget -O "Pride_and_Prejudice_01.mp3" "https://archive.org/download/pride_prejudice_0808_librivox/prideprejudice_01_austen_64kb.mp3"
wget -O "Pride_and_Prejudice_02.mp3" "https://archive.org/download/pride_prejudice_0808_librivox/prideprejudice_02_austen_64kb.mp3"
# ... (continue for all chapters)

# Method 2: Use the provided script
cd ../../../
./download-pride-and-prejudice.sh
```

**Option B: Manual Download (Easier)**
1. Visit: https://librivox.org/pride-and-prejudice-by-jane-austen/
2. Download individual MP3 chapters
3. Save them to: `audiobooks/Jane Austen/Pride and Prejudice/`

### Step 4: Access Your Setup

1. **Audiobookshelf**: http://localhost:13378
   - First time: Create an account
   - Add library: Point to `/audiobooks`
   - Scan for books

2. **File Browser** (for easy uploads): http://localhost:8080
   - No login required
   - Drag and drop more audiobooks here

## The Download Script (Because Automation is Love)

Save this as `download-pride-and-prejudice.sh`:

```bash
#!/bin/bash
set -e

echo "📚 Downloading Pride and Prejudice from LibriVox..."

BOOK_DIR="audiobookshelf-setup/audiobooks/Jane Austen/Pride and Prejudice"
mkdir -p "$BOOK_DIR"
cd "$BOOK_DIR"

# LibriVox Pride and Prejudice - All chapters
BASE_URL="https://archive.org/download/pride_prejudice_0808_librivox"

CHAPTERS=(
    "prideprejudice_01_austen_64kb.mp3:Chapter 01"
    "prideprejudice_02_austen_64kb.mp3:Chapter 02"  
    "prideprejudice_03_austen_64kb.mp3:Chapter 03"
    "prideprejudice_04_austen_64kb.mp3:Chapter 04"
    "prideprejudice_05_austen_64kb.mp3:Chapter 05"
    "prideprejudice_06_austen_64kb.mp3:Chapter 06"
    "prideprejudice_07_austen_64kb.mp3:Chapter 07"
    "prideprejudice_08_austen_64kb.mp3:Chapter 08"
    "prideprejudice_09_austen_64kb.mp3:Chapter 09"
    "prideprejudice_10_austen_64kb.mp3:Chapter 10"
    "prideprejudice_11_austen_64kb.mp3:Chapter 11"
    "prideprejudice_12_austen_64kb.mp3:Chapter 12"
    "prideprejudice_13_austen_64kb.mp3:Chapter 13"
    "prideprejudice_14_austen_64kb.mp3:Chapter 14"
    "prideprejudice_15_austen_64kb.mp3:Chapter 15"
    "prideprejudice_16_austen_64kb.mp3:Chapter 16"
    "prideprejudice_17_austen_64kb.mp3:Chapter 17"
    "prideprejudice_18_austen_64kb.mp3:Chapter 18"
    "prideprejudice_19_austen_64kb.mp3:Chapter 19"
    "prideprejudice_20_austen_64kb.mp3:Chapter 20"
    "prideprejudice_21_austen_64kb.mp3:Chapter 21"
    "prideprejudice_22_austen_64kb.mp3:Chapter 22"
    "prideprejudice_23_austen_64kb.mp3:Chapter 23"
    "prideprejudice_24_austen_64kb.mp3:Chapter 24"
    "prideprejudice_25_austen_64kb.mp3:Chapter 25"
    "prideprejudice_26_austen_64kb.mp3:Chapter 26"
    "prideprejudice_27_austen_64kb.mp3:Chapter 27"
    "prideprejudice_28_austen_64kb.mp3:Chapter 28"
    "prideprejudice_29_austen_64kb.mp3:Chapter 29"
    "prideprejudice_30_austen_64kb.mp3:Chapter 30"
    "prideprejudice_31_austen_64kb.mp3:Chapter 31"
    "prideprejudice_32_austen_64kb.mp3:Chapter 32"
    "prideprejudice_33_austen_64kb.mp3:Chapter 33"
    "prideprejudice_34_austen_64kb.mp3:Chapter 34"
    "prideprejudice_35_austen_64kb.mp3:Chapter 35"
    "prideprejudice_36_austen_64kb.mp3:Chapter 36"
    "prideprejudice_37_austen_64kb.mp3:Chapter 37"
    "prideprejudice_38_austen_64kb.mp3:Chapter 38"
    "prideprejudice_39_austen_64kb.mp3:Chapter 39"
    "prideprejudice_40_austen_64kb.mp3:Chapter 40"
    "prideprejudice_41_austen_64kb.mp3:Chapter 41"
    "prideprejudice_42_austen_64kb.mp3:Chapter 42"
    "prideprejudice_43_austen_64kb.mp3:Chapter 43"
    "prideprejudice_44_austen_64kb.mp3:Chapter 44"
    "prideprejudice_45_austen_64kb.mp3:Chapter 45"
    "prideprejudice_46_austen_64kb.mp3:Chapter 46"
    "prideprejudice_47_austen_64kb.mp3:Chapter 47"
    "prideprejudice_48_austen_64kb.mp3:Chapter 48"
    "prideprejudice_49_austen_64kb.mp3:Chapter 49"
    "prideprejudice_50_austen_64kb.mp3:Chapter 50"
    "prideprejudice_51_austen_64kb.mp3:Chapter 51"
    "prideprejudice_52_austen_64kb.mp3:Chapter 52"
    "prideprejudice_53_austen_64kb.mp3:Chapter 53"
    "prideprejudice_54_austen_64kb.mp3:Chapter 54"
    "prideprejudice_55_austen_64kb.mp3:Chapter 55"
    "prideprejudice_56_austen_64kb.mp3:Chapter 56"
    "prideprejudice_57_austen_64kb.mp3:Chapter 57"
    "prideprejudice_58_austen_64kb.mp3:Chapter 58"
    "prideprejudice_59_austen_64kb.mp3:Chapter 59"
    "prideprejudice_60_austen_64kb.mp3:Chapter 60"
    "prideprejudice_61_austen_64kb.mp3:Chapter 61"
)

for chapter in "${CHAPTERS[@]}"; do
    filename=$(echo $chapter | cut -d: -f1)
    title=$(echo $chapter | cut -d: -f2)
    
    echo "⬇️ Downloading $title..."
    curl -L -o "$title.mp3" "$BASE_URL/$filename"
    
    # Optional: Add a small delay to be nice to the server
    sleep 1
done

echo "✅ Pride and Prejudice downloaded successfully!"
echo "📁 Location: $(pwd)"
echo "🎧 Total chapters: ${#CHAPTERS[@]}"
echo ""
echo "Next steps:"
echo "1. Start audiobookshelf: docker-compose up -d"
echo "2. Visit http://localhost:13378"
echo "3. Add library pointing to /audiobooks"
echo "4. Enjoy with your very patient girlfriend! 💕"
```

## Troubleshooting

### "Container won't start"
```bash
# Check logs
docker-compose logs audiobookshelf

# Permissions issue? Fix ownership:
sudo chown -R 1000:1000 data/ audiobooks/
```

### "Can't access web interface"
- Check http://localhost:13378 (not https)
- Make sure port 13378 isn't in use: `lsof -i :13378`
- Try restarting: `docker-compose restart`

### "Book not showing up"
1. Go to Settings → Libraries
2. Click "Scan" to refresh
3. Check file permissions in audiobooks folder

## Pro Tips

1. **Organize books properly**: 
   ```
   audiobooks/
   └── Author Name/
       └── Book Title/
           ├── Chapter 01.mp3
           ├── Chapter 02.mp3
           └── ...
   ```

2. **Add metadata**: Audiobookshelf can automatically fetch book covers and descriptions

3. **Mobile access**: Install the Audiobookshelf app and point it to your server

4. **Backup your library**: The `data/` folder contains your settings and progress

---

*Mission: Make girlfriend happy ✅*  
*Side effect: Learn Docker Compose ✅*  
*Bonus: Impress yourself ✅*