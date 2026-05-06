CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(18,2),
    stock INT
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2)
); 
INSERT INTO Medicines VALUES
(1, 'Paracetamol', 5000, 100),
(2, 'Amoxicillin', 15000, 5);

INSERT INTO Patient_Invoices VALUES
(1, 0),
(2, 100000); 
DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT o_message VARCHAR(255)
)
BEGIN
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_final DECIMAL(18,2);

    START TRANSACTION;

    -- 🚫 Check quantity hợp lệ
    IF p_quantity <= 0 THEN
        SET o_message = 'Thất bại: Số lượng không hợp lệ';
        ROLLBACK;

    ELSE
        -- Lấy thông tin thuốc
        SELECT price, stock INTO v_price, v_stock
        FROM Medicines
        WHERE medicine_id = p_medicine_id
        FOR UPDATE;

        -- 🚫 Không tồn tại thuốc
        IF v_price IS NULL THEN
            SET o_message = 'Thất bại: Thuốc không tồn tại';
            ROLLBACK;

        -- 🚫 Không đủ kho
        ELSEIF v_stock < p_quantity THEN
            SET o_message = 'Thất bại: Kho không đủ thuốc';
            ROLLBACK;

        ELSE
            -- ✅ Tính tiền
            SET v_total = p_quantity * v_price;

            -- ✅ Áp dụng giảm giá
            IF p_discount_code = 'NV-RIKKEI' THEN
                SET v_final = v_total * 0.5;
            ELSE
                SET v_final = v_total;
            END IF;

            -- ✅ Trừ kho
            UPDATE Medicines
            SET stock = stock - p_quantity
            WHERE medicine_id = p_medicine_id;

            -- ✅ Cộng nợ
            UPDATE Patient_Invoices
            SET total_due = total_due + v_final
            WHERE patient_id = p_patient_id;

            SET o_message = 'Thành công: Đã xử lý đơn thuốc';
            COMMIT;
        END IF;
    END IF;

END //

DELIMITER ;