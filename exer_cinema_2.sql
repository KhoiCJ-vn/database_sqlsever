-- BT1: 
SELECT P.MaPhim, P.TenPhim, COUNT(PTL.MaTheLoai) AS TONGSOTHELOAIPHIM
FROM Phim P 
LEFT JOIN PhimTheLoai PTL 
ON PTL.MaPhim = P.MaPhim
GROUP BY P.MaPhim, P.TenPhim;
GO

-- BT2:
SELECT P.MaPhim, P.TenPhim, COUNT(PTL.MaTheLoai) + 1 AS TONGSOTHELOAIPHIM
FROM Phim P
LEFT JOIN PhimTheLoai PTL 
ON P.MaPhim = PTL.MaPhim
WHERE NOT EXISTS (
	SELECT 1 
	FROM PhimTheLoai PTL1
	WHERE PTL1.MaPhim = P.MaPhim AND PTL1.MaTheLoai = P.MaTheLoaiChinh
)
GROUP BY P.MaPhim, P.TenPhim;
GO

-- BT3: 
SELECT P.MaPhim, P.TenPhim
FROM Phim P
LEFT JOIN KeHoach KH
ON KH.MaPhim = P.MaPhim
GROUP BY P.MaPhim, P.TenPhim
HAVING COUNT(KH.MaPhim) > 3;
GO

-- BT4:
-- Tuổi được tính từ năm 2026 đến năm sinh của họ
SELECT Q.MaQuan, Q.TenQuan, TP.TenThanhPho
FROM Quan Q
INNER JOIN ThanhPho TP 
ON Q.MaThanhPho = TP.MaThanhPho
INNER JOIN ThanhVien TV
ON TV.MaQuan = Q.MaQuan
WHERE (2026 - TV.NamSinh) < 30 AND TV.GioiTinh = 'True'
GROUP BY Q.MaQuan, Q.TenQuan, TP.TenThanhPho
HAVING COUNT(TV.MaThanhVien) > 100;
GO

-- BT5: 
SELECT TOP 1 WITH TIES
	CR.MaCum, CR.TenCum
FROM CumRap CR
INNER JOIN KeHoach KH 
ON KH.MaCum = CR.MaCum
GROUP BY CR.MaCum, CR.TenCum
ORDER BY COUNT(KH.MaPhim) DESC
;
-- Có thể dùng hàm window function OVER() để rút gọn những subquery
GO

-- BT6:
SELECT TOP 1 WITH TIES
	LC.NgayChieu
FROM LichChieu LC
INNER JOIN Phim P
ON LC.MaPhim = P.MaPhim
INNER JOIN Ve V
ON V.MaPhim = P.MaPhim
INNER JOIN LoaiGhe LG 
ON LG.MaLoaiGhe = V.MaLoaiGhe
WHERE LC.NgayChieu BETWEEN '2015-09-01' AND '2015-12-31'
GROUP BY LC.NgayChieu
ORDER BY SUM(LG.SLGhe) DESC
;
GO

-- BT7:
SELECT DISTINCT TOP 1 WITH TIES
    P.MaPhim, P.TenPhim
FROM Phim P
INNER JOIN Ve V
    ON V.MaPhim = P.MaPhim
GROUP BY P.MaPhim, P.TenPhim
ORDER BY SUM(
	CASE  
		WHEN V.MaLoaiGhe = N'GĐI' THEN 1
	END
) ASC;
GO
-- Đếm luôn những vẽ không có ghế đôi luôn -> nó là tổng số vé loại ghế đôi = 0 -> là ít nhất 

-- BT8: 
SELECT DISTINCT CR.MaCum, CR.TenCum
FROM CumRap CR
INNER JOIN Rap R 
ON R.MaCum = CR.MaCum
INNER JOIN LichChieu LC 
ON LC.MaRap = R.MaRap
INNER JOIN Phim P 
ON P.MaPhim = LC.MaPhim
WHERE P.TenPhim = N'Em là bà ngoại của anh'
GROUP BY CR.MaCum, CR.TenCum
HAVING COUNT(DISTINCT LC.NgayChieu) > 20;
GO

-- BT9: 
SELECT P.MaPhim, P.TenPhim, LC.NgayChieu, R.MaRap, SC.MaSuat, R.TongGhe, SUM(LG.SLGhe)
FROM Phim P
INNER JOIN LichChieu LC ON LC.MaPhim = P.MaPhim
INNER JOIN Rap R ON R.MaRap = LC.MaRap
INNER JOIN Ve V ON V.MaPhim = P.MaPhim AND V.MaRap = R.MaRap AND V.NgayChieu = LC.NgayChieu
INNER JOIN SuatChieu SC ON SC.MaSuat = V.MaSuat
INNER JOIN LoaiGhe LG ON LG.MaLoaiGhe = V.MaLoaiGhe
GROUP BY P.MaPhim, P.TenPhim, LC.NgayChieu, R.MaRap, SC.MaSuat, R.TongGhe
HAVING SUM(LG.SLGhe) = R.TongGhe;
GO

-- BT10: 
SELECT P.MaPhim, P.TenPhim 
FROM Phim P 
WHERE EXISTS (SELECT 1 FROM LichChieu LC WHERE LC.MaPhim = P.MaPhim)
	AND NOT EXISTS (
		SELECT 1 
		FROM LichChieu LC 
		CROSS APPLY string_split(LC.ChuoiMaSuat, ',') MASUAT
		INNER JOIN Rap R ON LC.MaRap = R.MaRap
		WHERE P.MaPhim = LC.MaPhim
			AND R.TongGhe <> (
				CASE 
					WHEN EXISTS
					(
						SELECT 1 
						FROM LoaiGhe LG 
						INNER JOIN Ve V ON LG.MaLoaiGhe = V.MaLoaiGhe 
						WHERE V.NgayChieu = LC.NgayChieu AND V.MaPhim = P.MaPhim AND V.MaRap = R.MaRap AND V.MaSuat = MASUAT.value
					)
					THEN 
					(
						SELECT SUM(LG.SLGhe)
						FROM LoaiGhe LG 
						INNER JOIN Ve V ON LG.MaLoaiGhe = V.MaLoaiGhe 
						WHERE V.NgayChieu = LC.NgayChieu AND V.MaPhim = P.MaPhim AND V.MaRap = R.MaRap AND V.MaSuat = MASUAT.value
					)
					ELSE 0
				END
			)

	)
;
GO


-- BT11: 
SELECT R.MaRap, CR.TenCum, LG.MaLoaiGhe, LG.TenLoaiGhe
	, SUM((RG.SoGheKetThuc - RG.SoGheBatDau + 1) / LG.SLGhe) AS TONGSOGHE
FROM Rap R 
INNER JOIN CumRap CR ON CR.MaCum = R.MaCum
INNER JOIN RapGhe RG ON RG.MaRap = R.MaRap
INNER JOIN LoaiGhe LG ON LG.MaLoaiGhe = RG.MaLoaiGhe
GROUP BY R.MaRap, CR.TenCum, LG.MaLoaiGhe, LG.TenLoaiGhe
;
GO

-- BT12: 
SELECT TOP 1 WITH TIES
	R.MaRap, CR.TenCum
FROM Rap R 
INNER JOIN CumRap CR ON CR.MaCum = R.MaCum
INNER JOIN RapGhe RG ON RG.MaRap = R.MaRap
INNER JOIN LoaiGhe LG ON LG.MaLoaiGhe = RG.MaLoaiGhe
WHERE LG.MaLoaiGhe = N'GGĐ'
GROUP BY R.MaRap, CR.TenCum
ORDER BY SUM((RG.SoGheKetThuc - RG.SoGheBatDau + 1)) DESC; 
GO

-- BT13: 
SELECT TOP 1 WITH TIES
	CR.MaCum, CR.TenCum
FROM CumRap CR
INNER JOIN Rap R ON R.MaCum = CR.MaCum
INNER JOIN RapGhe RG ON RG.MaRap = R.MaRap
INNER JOIN LoaiGhe LG ON LG.MaLoaiGhe = RG.MaLoaiGhe
GROUP BY CR.MaCum, CR.TenCum
ORDER BY SUM((RG.SoGheKetThuc - RG.SoGheBatDau + 1)) DESC
;
GO