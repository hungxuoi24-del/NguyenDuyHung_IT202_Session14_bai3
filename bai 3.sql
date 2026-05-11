-- Dữ liệu đầu vào: p_patient_id, p_medicine_id, p_quantity, dùng tham số IN
-- Dữ liệu đầu ra: "Đã cấp phát thành công" , "Lỗi: số lượng tồn kho ko đủ!", dùng tham số OUT.
-- Áp dụng TRANSACTION để đảm bảo trừ kho rồi cộng vào công nợ phải thực hiện tất cả hoặc ko làm gì.
-- Nếu số lượng vượt tồn hoặc có lỗi thì ROLLBACK 
USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,           
    IN p_medicine_id INT,           
    IN p_quantity INT,               
    OUT p_message VARCHAR(255)       
)
BEGIN
    -- Biến lưu tồn kho hiện tại
    DECLARE v_stock INT;

    -- Biến lưu giá thuốc
    DECLARE v_price DECIMAL(18,2);

    -- Biến tính tổng tiền
    DECLARE v_total DECIMAL(18,2);

    -- Nếu có lỗi SQL thì rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi: He thong gap su co';
    END;

    -- Bắt đầu transaction
    START TRANSACTION;

    -- Lấy tồn kho và giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        ROLLBACK;
        SET p_message = 'Loi: So luong ton kho khong du';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Tính tổng tiền thuốc
        SET v_total = v_price * p_quantity;

        -- Cộng công nợ cho bệnh nhân
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;
        SET p_message = 'Da cap phat thanh cong';
    END IF;
END //
DELIMITER ;

-- CẤp phát hợp lệ
CALL DispenseMedicine(1, 2, 2, @msg);
SELECT @msg;

SELECT * FROM Medicines
WHERE medicine_id = 2;
SELECT * FROM Patient_Invoices
WHERE patient_id = 1;

-- Vượt qá tồn kho
CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg;
