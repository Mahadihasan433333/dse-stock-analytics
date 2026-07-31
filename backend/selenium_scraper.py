import time
from bs4 import BeautifulSoup

# Try importing undetected_chromedriver for Cloudflare bypass, fallback to standard selenium
try:
    import undetected_chromedriver as uc
    HAS_UC = True
except ImportError:
    from selenium import webdriver
    from selenium.webdriver.chrome.options import Options
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.common.by import By
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    HAS_UC = False


def get_driver():
    """Initializes Chrome driver using modern headless mode without local deadlocks or Cloudflare blocks."""
    if HAS_UC:
        print("[INFO] Using undetected-chromedriver (Cloudflare Bypass enabled)...")
        options = uc.ChromeOptions()
        options.add_argument("--headless=new")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--disable-gpu")
        options.add_argument("--window-size=1920,1080")
        
        # undetected_chromedriver automatically patches ChromeDriver binary flags
        driver = uc.Chrome(options=options)
    else:
        print("[WARNING] undetected-chromedriver not found; using standard Selenium Options...")
        options = Options()
        options.add_argument("--headless=new")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--disable-gpu")
        options.add_argument("--remote-debugging-port=9222")
        options.add_argument("--window-size=1920,1080")
        options.add_argument(
            "user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36"
        )
        service = Service(host="127.0.0.1")
        driver = webdriver.Chrome(service=service, options=options)
        
        driver.execute_cdp_cmd(
            "Page.addScriptToEvaluateOnNewDocument",
            {
                "source": """
                    Object.defineProperty(navigator, 'webdriver', {
                        get: () => undefined
                    })
                """
            }
        )

    return driver


def fetch_dse_with_selenium():
    url = "https://dsebd.org/latest_share_price_scroll_l.php"
    print("Initializing Selenium with modern headless mode (--headless=new)...")

    driver = get_driver()
    try:
        print(f"Navigating to {url}...")
        driver.get(url)

        # Allow time for Cloudflare challenge check or dynamic rendering
        time.sleep(5)

        page_source = driver.page_source
        soup = BeautifulSoup(page_source, 'html.parser')

        table = soup.find('table', class_='table') or soup.find('table')
        if not table:
            print("Warning: No table found in page source. Cloudflare may have served a captcha challenge page.")
            return []

        rows = table.find_all('tr')[1:]
        stocks = []
        for row in rows:
            cols = row.find_all('td')
            if len(cols) >= 10:
                ticker = cols[1].text.strip()
                if ticker and ticker != 'TRADING CODE':
                    stocks.append({
                        'Ticker': ticker,
                        'LTP': cols[2].text.strip(),
                        'High': cols[3].text.strip(),
                        'Low': cols[4].text.strip(),
                        'Close': cols[5].text.strip(),
                        'Change': cols[7].text.strip()
                    })

        print(f"Successfully extracted {len(stocks)} stock records using Selenium!")
        return stocks
    finally:
        try:
            driver.quit()
        except Exception:
            pass


if __name__ == "__main__":
    stocks = fetch_dse_with_selenium()
    if stocks:
        print("\nPreview of first 5 stocks:")
        for stock in stocks[:5]:
            print(stock)
