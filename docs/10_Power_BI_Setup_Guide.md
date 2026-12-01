# Power BI Dashboard Setup Guide
## Revenue Leak Intelligence System

---

## **STEP 1: Download Power BI Desktop**

1. Go to: https://powerbi.microsoft.com/desktop/
2. Click "Download Free"
3. Install Power BI Desktop
4. Launch the application

---

## **STEP 2: Connect to MySQL Database**

### Method A: Direct MySQL Connection
1. In Power BI Desktop, click **Get Data** → **Database** → **MySQL**
2. Enter connection details:
   ```
   Server: localhost
   Database: olist_ecommerce
   ```
3. Click **OK**
4. Enter your MySQL credentials when prompted
5. Select these tables:
   - ✅ orders
   - ✅ order_items
   - ✅ customers
   - ✅ sellers
   - ✅ products
   - ✅ order_reviews
6. Click **Load**

### Method B: Import from CSV (Alternative)
If MySQL connection fails:
1. Click **Get Data** → **Text/CSV**
2. Navigate to your dataset folder
3. Select each CSV file and load them
4. Create relationships in Model view

---

## **STEP 3: Create Relationships**

Go to **Model View** (left sidebar icon) and create these relationships:

```
orders[customer_id] → customers[customer_id] (Many-to-One)
orders[order_id] → order_items[order_id] (One-to-Many)
orders[order_id] → order_reviews[order_id] (One-to-One)
order_items[seller_id] → sellers[seller_id] (Many-to-One)
order_items[product_id] → products[product_id] (Many-to-One)
```

---

## **STEP 4: Create DAX Measures**

Click **Modeling** → **New Measure** and create each measure below:

### **Executive KPIs**

```dax
// 1. Total GMV
Total GMV = SUM(order_items[price])

// 2. Total Freight
Total Freight = SUM(order_items[freight_value])

// 3. Total Orders
Total Orders = DISTINCTCOUNT(orders[order_id])

// 4. Delivered Orders
Delivered Orders = 
CALCULATE(
    DISTINCTCOUNT(orders[order_id]),
    orders[order_status] = "delivered"
)

// 5. Canceled Orders
Canceled Orders = 
CALCULATE(
    DISTINCTCOUNT(orders[order_id]),
    orders[order_status] = "canceled"
)

// 6. Cancellation Rate %
Cancellation Rate % = 
DIVIDE([Canceled Orders], [Total Orders]) * 100

// 7. On-Time Delivery Rate %
On-Time Delivery Rate % = 
VAR LateOrders = 
    CALCULATE(
        DISTINCTCOUNT(orders[order_id]),
        orders[order_status] = "delivered",
        orders[order_delivered_customer_date] > orders[order_estimated_delivery_date]
    )
RETURN
    DIVIDE([Delivered Orders] - LateOrders, [Delivered Orders]) * 100

// 8. Average Delivery Days
Average Delivery Days = 
AVERAGEX(
    FILTER(orders, orders[order_status] = "delivered"),
    DATEDIFF(orders[order_purchase_timestamp], orders[order_delivered_customer_date], DAY)
)

// 9. Financial Exposure (Cancellations)
Financial Exposure = 
CALCULATE(
    SUM(order_items[price]) + SUM(order_items[freight_value]),
    orders[order_status] = "canceled"
)

// 10. Freight to Price Ratio %
Freight to Price Ratio % = 
DIVIDE(SUM(order_items[freight_value]), SUM(order_items[price])) * 100
```

### **Revenue Leakage Measures**

```dax
// 11. High Freight Items Count
High Freight Items = 
CALCULATE(
    COUNTROWS(order_items),
    order_items[freight_value] / order_items[price] > 0.20
)

// 12. High Freight Exposure
High Freight Exposure = 
CALCULATE(
    SUM(order_items[price]),
    order_items[freight_value] / order_items[price] > 0.20
)

// 13. Late Delivery Count
Late Delivery Count = 
CALCULATE(
    COUNTROWS(orders),
    orders[order_status] = "delivered",
    orders[order_delivered_customer_date] > orders[order_estimated_delivery_date]
)

// 14. Late Delivery Exposure
Late Delivery Exposure = [Late Delivery Count] * 136.68

// 15. Total Leakage Exposure
Total Leakage Exposure = [Financial Exposure] + [High Freight Exposure] + [Late Delivery Exposure]
```

### **Customer Intelligence Measures**

```dax
// 16. Total Customers
Total Customers = DISTINCTCOUNT(customers[customer_id])

// 17. Repeat Customer Rate
Repeat Customer Rate % = 
VAR CustomersWithMultipleOrders = 
    CALCULATE(
        DISTINCTCOUNT(orders[customer_id]),
        FILTER(
            VALUES(orders[customer_id]),
            CALCULATE(COUNTROWS(orders)) > 1
        )
    )
RETURN
    DIVIDE(CustomersWithMultipleOrders, [Total Customers]) * 100

// 18. Average Order Value
Average Order Value = 
DIVIDE([Total GMV], [Total Orders])

// 19. Customer Lifetime Value
Customer Lifetime Value = 
AVERAGEX(
    VALUES(orders[customer_id]),
    CALCULATE(SUM(order_items[price]))
)

// 20. Average Review Score
Average Review Score = 
AVERAGE(order_reviews[review_score])

// 21. Positive Review Rate %
Positive Review Rate % = 
CALCULATE(
    COUNTROWS(order_reviews),
    order_reviews[review_score] >= 4
) / COUNTROWS(order_reviews) * 100
```

### **Seller Performance Measures**

```dax
// 22. Total Sellers
Total Sellers = DISTINCTCOUNT(sellers[seller_id])

// 23. Revenue per Seller
Revenue per Seller = 
DIVIDE([Total GMV], [Total Sellers])

// 24. Top Seller Revenue
Top Seller Revenue = 
MAXX(
    VALUES(sellers[seller_id]),
    CALCULATE(SUM(order_items[price]))
)
```

### **Time Intelligence Measures**

```dax
// 25. Create a Date Table first
// Go to Modeling → New Table
DateTable = 
ADDCOLUMNS(
    CALENDAR(MIN(orders[order_purchase_timestamp]), MAX(orders[order_purchase_timestamp])),
    "Year", YEAR([Date]),
    "Month", FORMAT([Date], "MMMM"),
    "MonthNumber", MONTH([Date]),
    "Quarter", "Q" & FORMAT([Date], "Q"),
    "Day", DAY([Date]),
    "Weekday", FORMAT([Date], "dddd")
)

// 26. GMV This Month
GMV This Month = 
CALCULATE(
    [Total GMV],
    MONTH(orders[order_purchase_timestamp]) = MONTH(TODAY()),
    YEAR(orders[order_purchase_timestamp]) = YEAR(TODAY())
)

// 27. GMV Last Month
GMV Last Month = 
CALCULATE(
    [Total GMV],
    MONTH(orders[order_purchase_timestamp]) = MONTH(TODAY()) - 1,
    YEAR(orders[order_purchase_timestamp]) = YEAR(TODAY())
)

// 28. Month over Month Growth
MoM Growth % = 
DIVIDE([GMV This Month] - [GMV Last Month], [GMV Last Month]) * 100
```

---

## **STEP 5: Build Page 1 - Executive Intelligence**

### Add Card Visuals (Top Row)
1. Click **Card** visual from Visualizations pane
2. Drag these measures:
   - Card 1: **Total GMV** (Format: Currency, $13.59M)
   - Card 2: **Cancellation Rate %** (Format: Percentage, 0.63%)
   - Card 3: **On-Time Delivery Rate %** (Format: Percentage, 93.2%)
   - Card 4: **Financial Exposure** (Format: Currency, $106K)

### Add Line Chart (Middle)
1. Click **Line Chart** visual
2. Axis: Create hierarchy Year → Month from DateTable
3. Values: **Total GMV**
4. Add secondary line for **Financial Exposure**

### Add KPI Visual
1. Click **KPI** visual
2. Indicator: **Average Delivery Days**
3. Target: 10 days
4. Trend axis: Month

---

## **STEP 6: Build Page 2 - Revenue Leakage**

### Add Waterfall Chart
1. Click **Waterfall Chart**
2. Category: Create calculated column for leakage type
3. Y-Axis: Financial exposure by category

### Add Treemap
1. Click **Treemap**
2. Category: product_category_name
3. Values: **Financial Exposure**

### Add Table Visual
1. Click **Table**
2. Columns: Order ID, Customer, Total Value, Status, Date
3. Filter: Status = "canceled"

---

## **STEP 7: Build Page 3 - Operational Risk**

### Add Filled Map
1. Click **Filled Map**
2. Location: customer_state or seller_state
3. Color saturation: **Late Delivery Count**

### Add Scatter Chart
1. Click **Scatter Chart**
2. X-Axis: Average Delivery Days (by seller)
3. Y-Axis: Cancellation Rate % (by seller)
4. Size: Total GMV
5. Legend: Seller name

---

## **STEP 8: Build Page 4 - Customer Intelligence**

### Add Matrix Visual (RFM)
1. Click **Matrix**
2. Rows: customer_id
3. Columns: Recency, Frequency, Monetary scores
4. Apply conditional formatting (Red-Yellow-Green)

### Add Donut Chart
1. Click **Donut Chart**
2. Legend: review_score (1-5)
3. Values: Count of reviews

---

## **STEP 9: Build Page 5 - Decision Centre**

### Add Priority Table
1. Click **Table**
2. Columns:
   - Issue Name
   - Financial Exposure
   - Severity (calculated column)
   - Confidence (calculated column)
   - Recommended Action

### Add Scatter Chart (Priority Matrix)
1. X-Axis: Severity Score (1-5)
2. Y-Axis: Confidence Score (1-5)
3. Size: Financial Exposure
4. Legend: Issue Category

---

## **STEP 10: Apply Professional Formatting**

### Theme Colors
1. Go to **View** → **Themes** → **Customize Current Theme**
2. Set these colors:
   ```
   Primary: #2E86AB (Deep Blue)
   Secondary: #A23B72 (Purple)
   Accent 1: #F18F01 (Orange)
   Accent 2: #C73E1D (Red)
   Background: #FFFFFF
   Text: #333333
   ```

### Format All Visuals
1. Select each visual
2. Format pane → General:
   - Background: White
   - Border: Light gray, 1px
   - Shadow: Off
3. Title:
   - Color: #333333
   - Font: Segoe UI
   - Size: 14pt
4. Data labels:
   - Color: #666666
   - Font: Segoe UI
   - Size: 11pt

---

## **STEP 11: Add Interactivity**

### Add Slicers
1. Click **Slicer** visual
2. Add these slicers to each page:
   - Date Range (from DateTable[Date])
   - State (from customers[customer_state])
   - Category (from products[product_category_name])

### Enable Cross-Filtering
1. Go to **Format** → **Edit Interactions**
2. Ensure slicers filter all visuals on the page
3. Test by clicking different date ranges

---

## **STEP 12: Save and Publish**

1. **Save** your file as: `Revenue_Leakage_Intelligence.pbix`
2. **Publish** to Power BI Service (optional):
   - Click **Publish** button
   - Sign in to Power BI account
   - Select workspace
3. **Share** with stakeholders

---

## **Troubleshooting**

### MySQL Connection Issues
- Install MySQL Connector/NET from: https://dev.mysql.com/downloads/connector/net/
- Restart Power BI Desktop
- Try connection again

### Data Not Loading
- Check table names match exactly
- Verify column names in DAX measures
- Ensure relationships are created correctly

### Visuals Not Showing Data
- Check filters are not too restrictive
- Verify measures reference correct table/column names
- Clear all filters and rebuild visual

---

## **Final Checklist**

- [ ] All 5 pages created
- [ ] All 28 DAX measures created
- [ ] Relationships configured correctly
- [ ] Theme colors applied
- [ ] Slicers working
- [ ] Cross-filtering enabled
- [ ] File saved as .pbix
- [ ] Dashboard tested with sample selections

---

## **Expected Results**

When complete, your dashboard should show:

**Page 1 - Executive Intelligence:**
- Total GMV: ~$13.59M
- Cancellation Rate: ~0.63%
- On-Time Delivery: ~93.2%
- Financial Exposure: ~$106K

**Page 2 - Revenue Leakage:**
- Waterfall showing GMV erosion
- Treemap of cancellation by category
- Table of canceled orders

**Page 3 - Operational Risk:**
- Map showing delay hotspots by state
- Scatter plot of seller performance

**Page 4 - Customer Intelligence:**
- RFM matrix with customer segments
- Review score distribution

**Page 5 - Decision Centre:**
- Prioritized issue list
- Action recommendations
- What-if scenario analysis

---

**Congratulations!** You now have a professional-grade Revenue Leak Intelligence dashboard ready for stakeholder presentations.