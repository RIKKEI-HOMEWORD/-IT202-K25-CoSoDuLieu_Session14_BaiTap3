USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS DispenseMedicine;
DELIMITER $$

CREATE PROCEDURE DispenseMedicine(IN p_patient_id  INT, IN p_medicine_id  INT, IN p_quantity INT, OUT p_message VARCHAR(255))
BEGIN

	DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2); 
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
        SET p_message = 'LỖi hệ thống khi cập nhật thuốc!';
	END;
        
    START TRANSACTION;
    
    SELECT stock, price INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    
    IF v_stock < p_quantity THEN
        
        ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE

        -- Trừ kho thuốc
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Tính tiền
        SET v_total = v_price * p_quantity;

        -- Cộng công nợ bệnh nhân
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END $$

DELIMITER ;

-- TRUONG HOP 1
CALL DispenseMedicine(1, 1, 10, @msg);

SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 1;

SELECT * FROM Patient_Invoices WHERE patient_id = 1;

-- TRUONG HOP 2
CALL DispenseMedicine(1, 2, 10, @msg);

SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 2;

SELECT * FROM Patient_Invoices WHERE patient_id = 1;