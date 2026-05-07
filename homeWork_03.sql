-- 1. Thiết kế I/O & Luồng logic
-- Để giải quyết yêu cầu đếm các trạng thái khác nhau trên cùng một dòng SELECT mà không làm ảnh hưởng đến tổng số lượng (COUNT(*)), chúng ta sử dụng kỹ thuật Aggregate Filter (Hàm tổng hợp kết hợp rẽ nhánh).

-- Ý tưởng xử lý: Thay vì dùng WHERE (vì WHERE sẽ loại bỏ các dòng không phải 'CANCELLED', khiến COUNT(*) không còn đúng tổng số đơn), chúng ta sẽ duyệt qua từng dòng của mỗi user_id và dùng logic rẽ nhánh để "gán điểm":

-- Với tổng đơn: Mỗi dòng dữ liệu xuất hiện, COUNT(*) tự động tăng thêm 1.

-- Với đơn hủy: Chúng ta dùng CASE WHEN. Nếu status = 'CANCELLED', ta trả về giá trị 1, ngược lại trả về 0. Khi dùng hàm SUM() bao ngoài CASE WHEN này, hệ thống sẽ cộng dồn các con số 1 và 0 đó lại. Kết quả cuối cùng chính là số lượng đơn bị hủy mà không làm mất đi thông tin của các đơn hàng khác trong nhóm.

-- 2. Triển khai SQL hoàn chỉnh

SELECT 
    user_id,
    COUNT(*) AS total_bookings, 
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS total_cancelled
FROM 
    Bookings
GROUP BY 
    user_id
HAVING 
    COUNT(*) >= 10 
    AND SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) > 5;