import requests
import urllib3
import time
from bs4 import BeautifulSoup

# Suppress the InsecureRequestWarning when using verify=False
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

def fetch_and_parse_dse():
    url = 'https://dsebd.org/latest_share_price_scroll_l.php'
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    }

    print("Fetching live data from Dhaka Stock Exchange...")
    
    try:
        response = requests.get(url, headers=headers, verify=False, timeout=15)
        response.raise_for_status()
    except requests.exceptions.RequestException as e:
        print(f"Failed to fetch data: {e}")
        return None

    print("Data fetched! Parsing the HTML table...\n")
    
    # Load the HTML into BeautifulSoup
    soup = BeautifulSoup(response.text, 'html.parser')
    
    # DSE data is typically inside a table element with the class 'table'
    table = soup.find('table', class_='table')
    if not table:
        table = soup.find('table') # Fallback if class name changes
        
    stocks = []
    
    # Find all table rows (<tr>). We skip the first row [1:] because it contains the column headers
    rows = table.find_all('tr')[1:]
    
    for row in rows:
        # Find all cells (<td>) in this row
        cols = row.find_all('td')
        
        # Ensure it's a valid data row (the DSE table usually has 11 columns)
        if len(cols) >= 10:
            # Extract text, stripping away extra whitespace
            ticker = cols[1].text.strip()
            ltp = cols[2].text.strip()          # Last Trading Price
            high = cols[3].text.strip()
            low = cols[4].text.strip()
            close_price = cols[5].text.strip()
            change = cols[7].text.strip()
            
            # Filter out empty rows or table artifacts
            if ticker and ticker != 'TRADING CODE':
                stocks.append({
                    'Ticker': ticker,
                    'LTP': ltp,
                    'High': high,
                    'Low': low,
                    'Close': close_price,
                    'Change': change
                })
                
    return stocks

if __name__ == "__main__":
    stock_data = fetch_and_parse_dse()
    
    if stock_data:
        print(f"Successfully extracted data for {len(stock_data)} stocks!\n")
        
        print("Here is a preview of the first 5 stocks:")
        print("-" * 50)
        for stock in stock_data[:5]:
            print(stock)