--a. Trigger INSERT bảng HoaDon — trg_DatPhong 
CREATE OR REPLACE TRIGGER trg_DatPhong
BEFORE INSERT ON HoaDon
FOR EACH ROW
DECLARE
    v_tt VARCHAR2(20);
    v_max NUMBER;
    v_gia NUMBER;
BEGIN
    SELECT TrangThai, SoNguoiToiDa, GiaTheoNgay
    INTO v_tt, v_max, v_gia
    FROM Phong
    WHERE MaPhong = :NEW.MaPhong;

    IF v_tt <> 'TRONG' THEN
        RAISE_APPLICATION_ERROR(-20001,'Phong khong trong');
    END IF;

    IF :NEW.SoNguoi > v_max THEN
        RAISE_APPLICATION_ERROR(-20002,'Vuot so nguoi');
    END IF;

    IF :NEW.NgayNhan >= :NEW.NgayTra THEN
        RAISE_APPLICATION_ERROR(-20003,'Ngay sai');
    END IF;

    :NEW.TongTien := (:NEW.NgayTra - :NEW.NgayNhan) * v_gia;

    UPDATE Phong SET TrangThai = 'DA_THUE'
    WHERE MaPhong = :NEW.MaPhong;
END;
/
--Test
INSERT INTO HoaDon VALUES ('HD01','KH01','P01',SYSDATE,SYSDATE+2,2,NULL,'CHO_NHAN');
SELECT * FROM HoaDon;
SELECT * FROM Phong;
--b. Trigger UPDATE TrangThai HoaDon — trg_CapNhatTrangThaiHD Trigger 
CREATE OR REPLACE TRIGGER trg_UpdateTrangThai
BEFORE UPDATE OF TrangThai ON HoaDon
FOR EACH ROW
BEGIN
    IF :OLD.TrangThai = 'CHO_NHAN' AND :NEW.TrangThai NOT IN ('DANG_O','HUY') THEN
        RAISE_APPLICATION_ERROR(-20001,'Sai trang thai');
    END IF;

    IF :OLD.TrangThai = 'DANG_O' AND :NEW.TrangThai <> 'DA_TRA' THEN
        RAISE_APPLICATION_ERROR(-20002,'Sai trang thai');
    END IF;

    IF :OLD.TrangThai IN ('DA_TRA','HUY') THEN
        RAISE_APPLICATION_ERROR(-20003,'Khong duoc sua');
    END IF;

    IF :NEW.TrangThai = 'DA_TRA' THEN
        UPDATE Phong SET TrangThai='TRONG' WHERE MaPhong=:OLD.MaPhong;

        INSERT INTO LichSuPhong
        VALUES (SEQ_LS.NEXTVAL,:OLD.MaPhong,:OLD.MaHD,:OLD.NgayNhan,:OLD.NgayTra,'Da tra');
    END IF;

    IF :NEW.TrangThai = 'HUY' THEN
        UPDATE Phong SET TrangThai='TRONG' WHERE MaPhong=:OLD.MaPhong;
    END IF;
END;
/
--test
UPDATE HoaDon 
SET TrangThai = 'DANG_O' 
WHERE MaHD = 'HD01';
SELECT * FROM Phong;
SELECT * FROM LichSuPhong;
--c. Compound Trigger UPDATE ChiPhiPhuThu — trg_SuaChiPhi
CREATE OR REPLACE TRIGGER trg_ChiPhi
FOR INSERT OR UPDATE ON ChiPhiPhuThu
COMPOUND TRIGGER

    g_count NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        g_count := 0;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
    BEGIN
        g_count := g_count + 1;

        IF g_count > 5 THEN
            RAISE_APPLICATION_ERROR(-20001,'Toi da 5 dong');
        END IF;

        IF :NEW.SoTien <= 0 OR :NEW.SoTien > 50000000 THEN
            RAISE_APPLICATION_ERROR(-20002,'Tien sai');
        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        UPDATE HoaDon hd
        SET TongTien = NVL(TongTien,0) +
        (SELECT NVL(SUM(SoTien),0)
         FROM ChiPhiPhuThu
         WHERE MaHD = hd.MaHD);
    END AFTER STATEMENT;

END;
/
--test
SELECT * FROM HoaDon WHERE MaHD='HD01';
--d. INSTEAD OF Trigger trên View — trg_vwPhongTrong_ins 
CREATE OR REPLACE VIEW vw_PhongTrong AS
SELECT * FROM Phong
WHERE TrangThai = 'TRONG';
