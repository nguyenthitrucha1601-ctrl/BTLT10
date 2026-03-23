--a. Trigger INSERT bảng NHAP – trg_Nhap 
CREATE OR REPLACE TRIGGER trg_Nhap
BEFORE INSERT ON Nhap
FOR EACH ROW
DECLARE
    v_dem NUMBER;
BEGIN
    -- Kiểm tra MaSP tồn tại
    SELECT COUNT(*) INTO v_dem
    FROM SanPham
    WHERE MaSP = :NEW.MaSP;

    IF v_dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'MaSP khong ton tai');
    END IF;

    -- Kiểm tra dữ liệu
    IF :NEW.SoLuongN <= 0 OR :NEW.DonGiaN <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'SoLuongN va DonGiaN phai > 0');
    END IF;

    -- Cập nhật kho
    UPDATE SanPham
    SET SoLuong = SoLuong + :NEW.SoLuongN
    WHERE MaSP = :NEW.MaSP;
END;
/
--Test
INSERT INTO Nhap VALUES (1, 'SP01', 10, 1000);
SELECT SoLuong FROM SanPham WHERE MaSP = 'SP01';
--Test sai MaSP
INSERT INTO Nhap VALUES (2, 'SP999', 5, 1000);
--b. Trigger INSERT XUAT – trg_Xuat
CREATE OR REPLACE TRIGGER trg_Xuat
BEFORE INSERT ON Xuat
FOR EACH ROW
DECLARE
    v_dem NUMBER;
    v_soluong NUMBER;
BEGIN
   
    SELECT COUNT(*) INTO v_dem
    FROM SanPham
    WHERE MaSP = :NEW.MaSP;

    IF v_dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'MaSP khong ton tai');
    END IF;

    SELECT SoLuong INTO v_soluong
    FROM SanPham
    WHERE MaSP = :NEW.MaSP;

    IF :NEW.SoLuongX > v_soluong THEN
        RAISE_APPLICATION_ERROR(-20002, 'Khong du so luong trong kho');
    END IF;

    UPDATE SanPham
    SET SoLuong = SoLuong - :NEW.SoLuongX
    WHERE MaSP = :NEW.MaSP;
END;
/
SELECT * FROM SanPham;
--Test
INSERT INTO Xuat VALUES (1, 'SP01', 20);
SELECT SoLuong FROM SanPham WHERE MaSP = 'SP03';
--c. Trigger DELETE XUAT – trg_XoaXuat
CREATE OR REPLACE TRIGGER trg_XoaXuat
AFTER DELETE ON Xuat
FOR EACH ROW
BEGIN
    UPDATE SanPham
    SET SoLuong = SoLuong + :OLD.SoLuongX
    WHERE MaSP = :OLD.MaSP;
END;
/
