-- Bài toán: Chuyển tiền
/*
        Chuyển tiền từ tài khoản A -> B
        - case 1: có đủ tiền để chuyển
        - case 2: không đủ tiền
        - case 3: không tồn tại tài khoản

        Accounts:
            - id
            - name
            - stk
            - balance

        Transfer: (Giao dịch): (Optional)
            - id
            - sender_id
            - receive_id
            - transfer_date
            - amount
            - message

*/

CREATE DATABASE ss14_transaction;
USE ss14_transaction;

CREATE TABLE accounts
(
    id      INT PRIMARY KEY AUTO_INCREMENT,
    name    VARCHAR(255),
    stk     VARCHAR(12),
    balance DECIMAL(10, 2)
);

INSERT INTO accounts (name, stk, balance)
VALUES ('Trần Việt Anh', '1234567890', 10000000),
       ('Nguyễn khắc Phong', '0987654321', 9000000);

-- Thực hiện chuyển tiền:

-- Cập nhật tiền (500 / lượt)
-- Người gửi việt anh
-- Trừ tiền tài khoản người gửi

/*
    - case 1: có đủ tiền để chuyển
    - case 2: không đủ tiền
    - case 3: không tồn tại tài khoản
*/



DELIMITER //
CREATE PROCEDURE proc_transfer_money(
    IN amount DECIMAL(10,2),
    IN sender_id INT,
    IN receive_id INT
)
BEGIN
    DECLARE sender_balance DECIMAL(10,2);

    SELECT balance INTO sender_balance FROM accounts WHERE id = sender_id;

    -- Bước 1: Mở Transaction
    START TRANSACTION;

    -- Bước 2: Tắt chế độ autocommit
    SET autocommit = 0;

    IF sender_balance < amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough money';
        ROLLBACK;
    END IF;

    -- Các bước thực thi câu lệnh
    UPDATE accounts SET balance = balance - amount - 500 WHERE id = sender_id;

    -- Người nhận là khắc phong
    -- Công tiền tài khoản người nhận
    UPDATE accounts SET balance = balance + amount WHERE id = receive_id;

    COMMIT;
END //;

CALL proc_transfer_money(900000,1,2);