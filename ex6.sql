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

    DECLARE v_price DECIMAL(18,2);
    DECLARE v_stock INT;
    DECLARE v_subtotal DECIMAL(18,2);
    DECLARE v_final_amount DECIMAL(18,2);

    -- Kiểm tra dữ liệu số lượng
    IF p_quantity <= 0 THEN

        SET p_message =
            'Failure: Invalid quantity';

    ELSE

        -- Lấy thông tin thuốc
        SELECT price, stock
        INTO v_price, v_stock
        FROM Medicines
        WHERE medicine_id = p_medicine_id;

        -- Kiểm tra tồn kho
        IF v_stock < p_quantity THEN

            SET p_message =
                'Failure: Insufficient stock';

        ELSE

            -- Tính tiền gốc
            SET v_subtotal =
                p_quantity * v_price;

            -- Áp dụng mã giảm giá
            IF p_discount_code = 'NV-RIKKEI' THEN

                SET v_final_amount =
                    v_subtotal * 0.5;

            ELSE

                SET v_final_amount =
                    v_subtotal;

            END IF;

            START TRANSACTION;

            -- Trừ kho
            UPDATE Medicines
            SET stock = stock - p_quantity
            WHERE medicine_id = p_medicine_id;

            -- Cộng công nợ
            UPDATE Patient_Invoices
            SET total_due =
                total_due + v_final_amount
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message =
                'Success: Prescription processed';

        END IF;

    END IF;

END //

DELIMITER ;
CALL ProcessPrescription(
    1,
    1,
    2,
    NULL,
    @message
);

SELECT @message;
