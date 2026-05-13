USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS ProcessPrescription;

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_message VARCHAR(200)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);

    -- Lấy tồn kho và đơn giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra đủ hàng hay không
    IF p_quantity > v_stock THEN

        SET p_message = 'That bai: Kho khong du thuoc';

    ELSE

        -- Trừ kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Tính tiền gốc
        SET v_total = p_quantity * v_price;

        -- Áp dụng mã giảm giá
        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_total = v_total * 0.5;
        END IF;

        -- Cộng công nợ cho bệnh nhân
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        SET p_message = 'Thanh cong: Da xu ly don thuoc';

    END IF;

END //

DELIMITER ;

-- 1. Kê đơn bình thường không mã giảm giá
CALL ProcessPrescription(
    1,
    1,
    2,
    NULL,
    @message
);

SELECT @message;


-- 2. Kê đơn có mã NV-RIKKEI
CALL ProcessPrescription(
    1,
    1,
    2,
    'NV-RIKKEI',
    @message
);

SELECT @message;


-- 3. Kê đơn vượt tồn kho
CALL ProcessPrescription(
    1,
    2,
    100,
    NULL,
    @message
);

SELECT @message;

SELECT * FROM Medicines;

SELECT * FROM Patient_Invoices;