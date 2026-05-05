import pandas as pd
from sqlalchemy import create_engine
import logging
import sys

# Configure professional logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

def run_legacy_data_etl(csv_filepath: str, db_connection_string: str) -> None:
    """
    Extracts legacy booking data from CSV, transforms/cleans it using Pandas, 
    and loads it into the new PostgreSQL database.
    """
    try:
        logging.info(f"Starting ETL pipeline. Extracting data from {csv_filepath}...")
        
        # 1. EXTRACT: Read the raw data
        raw_df = pd.read_csv(csv_filepath)
        logging.info(f"Extracted {len(raw_df)} rows.")

        # 2. TRANSFORM: Data cleaning and standardization
        logging.info("Transforming data...")
        
        # 2a. Standardize emails (lowercase, remove trailing spaces)
        raw_df['customer_email'] = raw_df['customer_email'].str.lower().str.strip()
        
        # 2b. Handle missing values in monetary columns
        raw_df['total_order_value'] = pd.to_numeric(raw_df['total_order_value'], errors='coerce').fillna(0.0)
        
        # 2c. Boolean conversion for add-ons (handle nulls as False)
        raw_df['has_addon'] = raw_df['has_addon'].map({'Yes': True, 'No': False}).fillna(False)
        
        # 2d. Parse dates securely (coerce invalid formats to NaT)
        raw_df['booking_date'] = pd.to_datetime(raw_df['booking_date'], format='%Y-%m-%d', errors='coerce')
        
        # 2e. Drop critical invalid rows (e.g., missing dates or emails)
        clean_df = raw_df.dropna(subset=['booking_date', 'customer_email']).copy()
        
        # 2f. Create a new calculated column
        clean_df['is_high_value'] = clean_df['total_order_value'] >= 200.0

        logging.info(f"Transformation complete. {len(clean_df)} valid rows remaining.")

        # 3. LOAD: Insert into the SQL database
        logging.info("Loading data into the database...")
        engine = create_engine(db_connection_string)
        
        # Load in chunks to prevent memory overload on large datasets
        clean_df.to_sql(name='historical_bookings', 
                        con=engine, 
                        if_exists='append', 
                        index=False, 
                        chunksize=1000)
                        
        logging.info("ETL Pipeline executed successfully! ")

    except Exception as e:
        logging.error(f"ETL Pipeline failed: {str(e)}")
        sys.exit(1)

# Entry point for the script
if __name__ == "__main__":
    # In a real environment, these would be loaded from .env variables
    CSV_FILE = "raw_data/legacy_bookings_2023.csv"
    DB_URL = "postgresql://user:password@localhost:5432/instrument_repair_db"
    
    run_legacy_data_etl(CSV_FILE, DB_URL)