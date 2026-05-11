DROP TRIGGER IF EXISTS AutoDeductWallet;

DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN

    DECLARE v_price DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_wallet_status VARCHAR(20);

    SELECT price
    INTO v_price
    FROM Services
    WHERE service_id = NEW.service_id;

    SELECT balance, status
    INTO v_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;

    IF v_wallet_status = 'Inactive' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';

    END IF;

    IF v_balance < v_price THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';

    END IF;

    SET NEW.actual_price = v_price;

    UPDATE Wallets
    SET balance = balance - v_price
    WHERE patient_id = NEW.patient_id;

END //

DELIMITER ;

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    1,
    1
);

SELECT *
FROM Wallets
WHERE patient_id = 1;

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    2,
    1
);

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    3,
    2
);