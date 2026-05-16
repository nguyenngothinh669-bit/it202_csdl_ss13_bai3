USE RikkeiClinicDB; 

CREATE TABLE Price_Changes_Log (
	log_id INT AUTO_INCREMENT PRIMARY KEY , 
    medicine_id INT NOT NULL , 
    old_price DECIMAL(10,2) NOT NULL , 
    new_price DECIMAL(10,2) NOT NULL , 
    change_type VARCHAR(20) NOT NULL , 
    price_difference DECIMAL(10,2) NOT NULL , 
    change_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
);  

DELIMITER //
CREATE TRIGGER TrackMedicinePriceChanges 
BEFORE UPDATE ON Medicines 
FOR EACH ROW 
BEGIN 
	IF NEW.price <= 0 THEN 
		SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
	END IF ; 
    
    IF NEW.price <> OLD.price THEN 
		IF NEW.price > OLD.price THEN 
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
            VALUES (OLD.medicine_id , OLD.price , NEW.price, 'TĂNG GIÁ' , NEW.price - OLD.price ) ; 
		ELSEIF NEW.price < OLD.price THEN 
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
            VALUES (OLD.medicine_id , OLD.price , NEW.price, 'GIẢM GIÁ' , NEW.price - OLD.price ) ; 
		END IF ; 
    END IF ; 
END //  
DELIMITER ;  

-- Kịch bản 1: Tăng giá hợp lệ (Hệ thống phải cập nhật và sinh log 'TĂNG GIÁ')
UPDATE Medicines 
SET price = 65000 
WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log; 

-- Kịch bản 2: Giảm giá hợp lệ (Hệ thống phải cập nhật và sinh log 'GIẢM GIÁ')
UPDATE Medicines 
SET price = 55000 
WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log; 

-- Kịch bản 3: Cập nhật tồn kho, giá không đổi (Hệ thống cập nhật thành công nhưng không sinh log rác) 
UPDATE Medicines 
SET stock = 120 
WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log; 

-- Kịch bản 4: Nhập giá lỗi số âm (Hệ thống phải chặn đứng giao dịch và trả ra thông báo lỗi) 
UPDATE Medicines 
SET price = -5000 
WHERE medicine_id = 1; 


