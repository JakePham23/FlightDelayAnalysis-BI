# Flight Delay Analysis - Business Intelligence Project

> **Đồ án môn học Business Intelligence**
> Xây dựng hệ thống Data Warehouse, ETL, OLAP Cube và Dashboard để phân tích & dự đoán độ trễ chuyến bay tại Mỹ.

---

## Mục Lục

- [Tổng Quan Dự Án](#-tổng-quan-dự-án)
- [Kiến Trúc Hệ Thống (Architecture)](#-kiến-trúc-hệ-thống-architecture)
- [Thiết Kế Data Warehouse](#-thiết-kế-data-warehouse)
    - [Mô hình dữ liệu NDS (3NF)](#1-normalized-data-store-nds---3nf)
    - [Mô hình Star Schema (DDS)](#2-dimensional-data-store-dds---star-schema)
- [Chi Tiết Dim & Fact](#-chi-tiết-dimension--fact)
- [Quy Trình Data Mining](#-quy-trình-data-mining)
- [Yêu Cầu & KPIs Dashboard](#-yêu-cầu--kpis-dashboard)
- [Hướng Dẫn Cài Đặt](#-hướng-dẫn-cài-đặt--sử-dụng)

---

## Tổng Quan Dự Án

Dự án này tập trung giải quyết bài toán phân tích nguyên nhân và xu hướng trễ chuyến bay (Flight Delay) dựa trên dữ liệu lịch sử vận hành hàng không.

**Dataset**: [US Dept. of Transportation - 2015 Flight Delays and Cancellations (Kaggle)](https://www.kaggle.com/datasets/usdot/flight-delays)
- **Flights**: 5.8 triệu chuyến bay
- **Airlines**: 14 hãng hàng không lớn
- **Airports**: 322 sân bay

**Công nghệ sử dụng**:
- **ETL**: SSIS (SQL Server Integration Services)
- **DW**: SQL Server 2019
- **OLAP**: SSAS (SQL Server Analysis Services) - Multidimensional
- **Viz**: Power BI
- **Mining**: SQL Server / Python (Logistic Regression)

---

## Kiến Trúc Hệ Thống (Architecture)

Hệ thống được thiết kế theo mô hình **Enterprise Data Warehouse** 3 tầng, đảm bảo kiểm soát luồng dữ liệu chặt chẽ:

<div align="center">
  <table border="0">
    <tr>
      <th align="center">1. Source</th>
      <th align="center">➡ (ETL)</th>
      <th align="center">2. Data Warehouse</th>
      <th align="center">➡ (Agg)</th>
      <th align="center">3. Serving</th>
      <th align="center">➡ (Viz)</th>
      <th align="center">4. Presentation</th>
    </tr>
    <tr>
      <td align="center" valign="middle">
        <strong>CSV Files</strong><br>
        <em>(Airlines, Flights, Airports)</em>
      </td>
      <td align="center" valign="middle">SSIS</td>
      <td align="center" valign="middle">
        <div style="border:1px solid #ddd; padding:5px; margin-bottom:5px;"><strong>Staging</strong> (Raw)</div>
        ⬇
        <div style="border:1px solid #ddd; padding:5px; margin-bottom:5px; margin-top:5px;"><strong>NDS</strong> (3NF)</div>
        ⬇
        <div style="border:1px solid #ddd; padding:5px; margin-top:5px;"><strong>DDS</strong> (Star Schema)</div>
      </td>
      <td align="center" valign="middle">SSAS</td>
      <td align="center" valign="middle">
        <strong>OLAP Cube</strong><br>
        <em>(Multidimensional)</em>
        <br>➕<br>
        <strong>Data Mining</strong>
      </td>
      <td align="center" valign="middle">MDX</td>
      <td align="center" valign="middle">
        <strong>Power BI</strong><br>
        <em>(Dashboard)</em>
      </td>
    </tr>
  </table>
</div>

### Chi tiết luồng dữ liệu (Data Flow):

1.  **Source Layer**: Dữ liệu đầu vào từ các file CSV (`Airlines.csv`, `Airports.csv`, `Flights.csv`).
2.  **Staging Area**: Nơi tập kết dữ liệu thô. Dữ liệu được load "nguyên trạng" (as-is) từ nguồn để giảm thiểu tác động đến hệ thống nguồn và phục vụ việc audit.
3.  **NDS (Normalized Data Store)**: Trung tâm của kho dữ liệu.
    *   Mô hình quan hệ (3NF).
    *   Hợp nhất dữ liệu từ nhiều nguồn.
    *   Lưu trữ lịch sử dài hạn.
4.  **DDS (Dimensional Data Store)**: Tầng phục vụ phân tích.
    *   Mô hình Star Schema (Fact/Dimension).
    *   Tối ưu cho tốc độ truy vấn.
    *   Dễ dàng cho người dùng nghiệp vụ (Business Users) hiểu và sử dụng.
5.  **Serving & Presentation**:
    *   **SSAS Cube**: Tính toán trước các aggregation, KPI phức tạp.
    *   **Data Mining**: Sử dụng dữ liệu sạch từ View để huấn luyện mô hình dự báo.
    *   **Power BI**: Trực quan hóa kết quả cuối cùng.


---

## Thiết Kế Data Warehouse

### Chi Tiết Dimension & Fact
### 3.1 Phân Tích Yêu Cầu & Mô Hình Hóa (Dimensional Modeling)

Dựa trên yêu cầu nghiệp vụ, hệ thống được thiết kế xoay quanh tiến trình (process) quản lý vận hành chuyến bay.

**Phân tích 4W1H (Who, Where, When, What, Why):**

| Yếu tố | Mô tả nghiệp vụ | Mapping Dimension/Fact |
| :--- | :--- | :--- |
| **Who (Ai)** | Hãng hàng không vận hành chuyến bay. | `Dim_Airline` |
| **Where (Ở đâu)** | Sân bay khởi hành & Sân bay đến (Địa điểm, Thành phố, Bang). | `Dim_Airport`, `Dim_Location` |
| **When (Khi nào)** | Thời điểm cất cánh/hạ cánh dự kiến và thực tế. | `Dim_Date` |
| **Why (Tại sao)** | Nguyên nhân hủy chuyến hoặc nguyên nhân gây trễ. | `Dim_Cancellation_Reason`, `Delay Causes Columns` |
| **What (Cái gì)** | Thống kê số lượng, thời gian bay, độ trễ. | `Fact_Flight` |

**Các Câu Hỏi Phân Tích Chính (Key Analytical Uses):**
1. **Time Series**: Phân tích xu hướng số lượng chuyến bay theo Tháng/Quý/Năm.
2. **Airline Performance**: Xếp hạng Top 5 hãng bay có tần suất hoạt động cao nhất và chỉ số đúng giờ (OTP) tốt nhất.
3. **Cancellation Analysis**: Tỷ lệ hủy chuyến theo từng nguyên nhân (Thời tiết, Kỹ thuật, An ninh...).
4. **Airport Bottlenecks**: Đánh giá thời gian trễ trung bình tại các sân bay đi (Origin) và đến (Dest) để xác định điểm nóng tắc nghẽn.

### 3.2 Chi Tiết Dimension & Fact

#### 1. Fact_Flight
Bảng trung tâm chứa các độ đo (Measures) về chuyến bay.

| Thuộc tính (Measure) | Ý nghĩa | Công thức / Ghi chú |
|----------------------|---------|---------------------|
| `Departure_Delay` | Độ trễ khởi hành | > 0: Trễ, < 0: Sớm (phút) |
| `Arrival_Delay` | Độ trễ đến nơi | KPI chính đánh giá performance |
| `Taxi_Out` / `Taxi_In` | Thời gian lăn bánh | Thời gian di chuyển trên đường băng |
| `Air_Time` | Thời gian bay thực | Chỉ tính thời gian trên không |
| `Distance` | Khoảng cách bay | Dặm (Miles) |
| `Cancelled` | Trạng thái hủy | 1 = Hủy, 0 = Không |
| `Diverted` | Trạng thái chuyển hướng | 1 = Chuyển hướng, 0 = Không |
| **Delay Causes** | | |
| `Air_System_Delay` | Trễ do hệ thống | Do NAS (National Aviation System) |
| `Security_Delay` | Trễ do an ninh | Check-in, terminal evacuation... |
| `Airline_Delay` | Trễ do hãng | Bảo trì, phi hành đoàn, tiếp nhiên liệu... |
| `Late_Aircraft_Delay` | Trễ tàu bay về muộn | Do chuyến bay trước đó bị trễ |
| `Weather_Delay` | Trễ do thời tiết | Bão, tuyết, tầm nhìn kém... |

#### 2. Dim_Date (Dimension Thời Gian)
Dùng để phân tích xu hướng theo các mốc thời gian.
- **Hierarchy**: `Year` → `Quarter` → `Month` → `Date`
- **Attributes**: `DayOfWeek` (Thứ), `IsWeekend`, `Holiday`, `Season` (Mùa).

#### 3. Dim_Airport (Dimension Sân Bay) - Role Playing
Sân bay đóng 2 vai trò trong một chuyến bay: **Origin** (Đi) và **Dest** (Đến). Trong SSAS sẽ xử lý thành 2 Role-Playing Dimensions.
- **Attributes**:
    - `Airport_NK`: Mã IATA (ví dụ: LAX, JFK)
    - `Airport_Name`: Tên đầy đủ
    - `City`, `State`, `Country`: Thông tin địa lý (Hierarchy: Country → State → City → Airport)
    - `Latitude`, `Longitude`: Dùng cho map visual.

#### 4. Dim_Airline (Dimension Hãng Bay)
- **Attributes**: `Airline_Name`, `IATA_Code`.
- **SCD**: Sử dụng SCD Type 2 (Is_Current, Effective_Date) để theo dõi lịch sử thay đổi tên/mã hãng (nếu có).

#### 5. Dim_Cancellation_Reason
Phân loại lý do hủy chuyến:
- **Code A**: Carrier (Lỗi hãng bay)
- **Code B**: Weather (Thời tiết)
- **Code C**: NAS (Hệ thống không lưu)
- **Code D**: Security (An ninh)

---

## 🤖 Quy Trình Data Mining

Đồ án sử dụng kỹ thuật **Logistic Regression** để dự đoán khả năng chuyến bay bị trễ (Delay > 15 phút).

### 1. Chuẩn bị dữ liệu (Data Preparation)
- **View nguồn**: `VW_Mining_FlightDelay`
- **Labeling (Gán nhãn)**: Tạo cột target `IsDelay15`.
  - `IsDelay15 = 1`: Nếu `Arrival_Delay > 15`
  - `IsDelay15 = 0`: Ngược lại.

### 2. Feature Engineering (Chọn đặc trưng)
Loại bỏ các biến gây rò rỉ dữ liệu (data leakage) như `Arrival_Time`, `Taxi_In` (vì chỉ biết khi chuyến bay đã kết thúc). Chỉ sử dụng các thông tin có sẵn trước khi cất cánh:
- **Time**: `Month`, `DayOfWeek`, `Scheduled_Departure_Hour`
- **Route**: `Origin_Airport`, `Dest_Airport`, `Distance`
- **Carrier**: `Airline_Code`
- **Weather**: Thông tin thời tiết tại sân bay đi (nếu có integrate).

### 3. Xử lý & Huấn luyện
- **Encoding**: One-Hot Encoding cho các biến phân loại (Airline, Airport).
- **Split**: Train/Test split (70/30).
- **Model**: Logistic Regression.
- **Evaluation**: Đánh giá qua Confusion Matrix, Precision, Recall, F1-Score.

---

## Yêu Cầu & KPIs Dashboard

Dashboard Power BI cần trả lời các câu hỏi quản trị sau:

1. **Tổng quan vận hành (Overview)**
   - Tổng số chuyến bay (Total Flights)
   - Tỉ lệ đúng giờ (**OTP** - On Time Performance)
   - Tỉ lệ hủy chuyến (Cancellation Rate)
   - Thời gian delay trung bình (Avg Delay Minutes)

2. **Phân tích nguyên nhân (Root Cause Analysis)**
   - Biểu đồ Pareto các loại delay (Weather vs Airline vs NAS...).
   - Nguyên nhân hủy chuyến bay phổ biến nhất.

3. **Phân tích xu hướng (Trend Analysis)**
   - Biểu đồ đường (Line Chart) thể hiện OTP theo tháng/quý.
   - Heatmap hiển thị khung giờ/ngày trong tuần thường xuyên bị delay.

4. **Hiệu quả hoạt động (Performance Analysis)**
   - **Top 5 Airlines**: Xếp hạng hãng bay đúng giờ nhất / hay delay nhất.
   - **Top 5 Airports**: Các sân bay bị tắc nghẽn nhiều nhất (Avg Delay cao nhất).

---

## Hướng Dẫn Cài Đặt & Sử Dụng

### Prerequisites
- SQL Server 2019 (Database Engine, SSIS, SSAS)
- Visual Studio 2019 + SSDT (SQL Server Data Tools)
- Power BI Desktop

### Các bước triển khai
1. **Database Setup**: Chạy lần lượt các script trong thư mục `script/`: `Stage.sql` > `NDS.sql` > `DDS.sql` > `Metadata.sql`.
2. **ETL Execution**: Mở `SSIS/FlightDelay_ETL.sln`, cấu hình Connection Manager và chạy package `Main.dtsx`.
3. **OLAP Deployment**: Mở `SSAS/MultidimensionalProject1.sln`, trỏ tới server SSAS local và Deploy.
4. **Dashboard**: Mở `Dashboard.pbix`, Refresh data để load dữ liệu mới nhất từ Cube/DDS.

---
**Nhóm thực hiện**: [CQ.BI#04-2025-HCMUS/22120230-Phạm Tấn Nghĩa]
