import json
import gzip
import requests
import csv
import os

# CONFIGURATION
# We limit to 10,000 to keep the file size manageable (~5-10MB).
# Set to None if you want to download EVERYTHING (warning: huge file).
RECORD_LIMIT = 10000 
OUTPUT_FILENAME = "video_game_reviews.csv"
DATA_URL = "http://snap.stanford.edu/data/amazon/productGraph/categoryFiles/reviews_Video_Games_5.json.gz"

def download_and_structure_data():
    print(f"🔌 Connecting to stream: {DATA_URL}...")
    
    # Open the CSV file for writing
    # newline='' is required for the csv module to handle line breaks correctly
    with open(OUTPUT_FILENAME, 'w', newline='', encoding='utf-8') as csvfile:
        
        # Define the columns we want in our structured CSV
        fieldnames = [
            'reviewerID', 
            'overall_rating', 
            'summary', 
            'review_text', 
            # These columns quantify the "unstructured-ness"
            'text_length_chars', 
            'shouting_count_(!)', 
            'confusion_count_(?)'
        ]
        
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
        writer.writeheader()

        count = 0
        
        # Start the stream
        with requests.get(DATA_URL, stream=True) as r:
            r.raise_for_status()
            
            # Decompress on the fly
            with gzip.open(r.raw, 'rt', encoding='utf-8') as f:
                print(f"✅ Stream established. Saving first {RECORD_LIMIT} records to '{OUTPUT_FILENAME}'...")
                
                for line in f:
                    if RECORD_LIMIT and count >= RECORD_LIMIT:
                        break
                    
                    try:
                        # 1. Parse the raw JSON (Unstructured source)
                        data = json.loads(line)
                        
                        # 2. Extract the raw text
                        raw_body = data.get('reviewText', '')
                        
                        # 3. Analyze the Unstructured Attributes
                        # Unstructured data varies wildly in length and composition.
                        # We calculate these metrics to prove it.
                        length = len(raw_body)
                        shouting = raw_body.count('!')
                        confusion = raw_body.count('?')
                        
                        # 4. Write the row to CSV
                        writer.writerow({
                            'reviewerID': data.get('reviewerID'),
                            'overall_rating': data.get('overall'),
                            'summary': data.get('summary'),
                            'review_text': raw_body,
                            'text_length_chars': length,
                            'shouting_count_(!)': shouting,
                            'confusion_count_(?)': confusion
                        })
                        
                        count += 1
                        if count % 1000 == 0:
                            print(f"   Saved {count} records...")
                            
                    except json.JSONDecodeError:
                        continue

    print(f"\n🎉 Done! Saved {count} reviews.")
    print(f"📂 File location: {os.path.abspath(OUTPUT_FILENAME)}")

if __name__ == "__main__":
    download_and_structure_data()
