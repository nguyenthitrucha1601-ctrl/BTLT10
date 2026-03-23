--a. Trigger UPDATE XUAT – trg_CapNhatXuat
CREATE OR REPLACE TRIGGER trg_CapNhatXuat
FOR UPDATE ON Xuat
COMPOUND TRIGGER

    BEFORE STATEMENT IS
    BEGIN
        pkg_state.g_row_count := 0;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
        v_soluong NUMBER;
        v_chenhlech NUMBER;
    BEGIN
        pkg_state.g_row_count := pkg_state.g_row_count + 1;

        IF pkg_state.g_row_count > 1 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Chi duoc cap nhat 1 dong');
        END IF;

        v_chenhlech := :NEW.SoLuongX - :OLD.SoLuongX;

        SELECT SoLuong INTO v_soluong
        FROM SanPham
        WHERE MaSP = :NEW.MaSP;

        IF v_chenhlech > v_soluong THEN
            RAISE_APPLICATION_ERROR(-20002, 'Khong du hang de cap nhat');
        END IF;

        UPDATE SanPham
        SET SoLuong = SoLuong - v_chenhlech
        WHERE MaSP = :NEW.MaSP;
    END BEFORE EACH ROW;
END;
/
--TEST

INSERT INTO Xuat VALUES (10, 'SP01', 10);
UPDATE Xuat
SET SoLuongX = 15
WHERE SoHDX = 10 AND MaSP = 'SP01';

SELECT SoLuong FROM SanPham WHERE MaSP = 'SP01';
--b. Trigger UPDATE bảng NHAP – trg_CapNhatNhap
CREATE OR REPLACE TRIGGER trg_CapNhatNhap
FOR UPDATE ON Nhap
COMPOUND TRIGGER
    BEFORE STATEMENT IS
    BEGIN
        pkg_state.g_row_count := 0;
    END BEFORE STATEMENT;
    BEFORE EACH ROW IS
        v_chenhlech NUMBER;
    BEGIN
        pkg_state.g_row_count := pkg_state.g_row_count + 1;
        IF pkg_state.g_row_count > 1 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Chi duoc cap nhat 1 dong');
        END IF;
        v_chenhlech := :NEW.SoLuongN - :OLD.SoLuongN;
        -- Cập nhật kho
        UPDATE SanPham
        SET SoLuong = SoLuong + v_chenhlech
        WHERE MaSP = :NEW.MaSP;
    END BEFORE EACH ROW;
END;
/
--Test
INSERT INTO Nhap VALUES (20, 'SP01', 10, 1000);
UPDATE Nhap
SET SoLuongN = 20
WHERE SoHDN = 20 AND MaSP = 'SP01';
SELECT SoLuong FROM SanPham WHERE MaSP = 'SP01';
c. Trigger DELETE NHAP – trg_XoaNhap
CREATE OR REPLACE TRIGGER trg_XoaNhap
AFTER DELETE ON Nhap
FOR EACH ROW
BEGIN
    UPDATE SanPham
    SET SoLuong = SoLuong - :OLD.SoLuongN
    WHERE MaSP = :OLD.MaSP;
END;
/
--Test
INSERT INTO Nhap VALUES (30, 'SP01', 10, 1000);
DELETE FROM Nhap
WHERE SoHDN = 30 AND MaSP = 'SP01';
SELECT SoLuong FROM SanPham WHERE MaSP = 'SP01';