# Bài làm DevOps – ShopLite

- Họ tên
- Mã sinh viên
- Lớp
- [Repository](https://github.com/Dtug06/HN-KS24-CNTT4_NguyenDoanhTuan_DevOps_DanhGiaNangLuc)

## Pha 1 (AI-0)

Tại thời điểm bắt đầu lượt hỗ trợ Pha 2, main đã push commit 89fc35f. Lịch sử đã có merge nhánh xuất CSV, hai dòng changelog được giữ và commit revert cấu hình tắt test. Hai script Intern đã có trên GitHub và còn lệch cấu hình đề bài. Commit chốt mốc 1 do hệ thống khảo thí xác nhận.

- [ ] 4.1.1 Git  - [ ] 4.1.2 Nginx  - [ ] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile  - [ ] 4.2.2 Docker Compose  - [ ] 4.2.3 CI

## Pha 2 (AI-2)

### Phần 4.1 và 4.2 hoàn thiện trong Pha 2

- Gỡ secrets.properties khỏi Git, giữ bản cục bộ và thêm quy tắc bỏ qua tệp này và .env ở mọi thư mục. Gắn tag có chú thích v2.0.0 tại commit hoàn tất phần Git.
- Sửa hai script Intern theo tên, cổng, chính sách restart và volume của đề. Bản thử đầu tiên xoá container PostgreSQL khi chạy lại. Lần chạy thứ hai đến trong lúc initdb đang ghi dữ liệu, dẫn đến lỗi thiếu global/pg_control. Cách sửa là dùng lại container hiện có, để PostgreSQL tiếp tục khởi tạo và giữ nguyên volume.
- Thêm Dockerfile đa giai đoạn với Gradle/JDK 17 và JRE 17, Compose gốc với bốn biến môi trường, và CI chạy test, build JAR và lưu artifact shoplite-build.
- [CI đầu tiên trong Pha 2 đã chạy thành công](https://github.com/Dtug06/HN-KS24-CNTT4_NguyenDoanhTuan_DevOps_DanhGiaNangLuc/actions/runs/46829630550).

#### Kết quả kiểm chứng trong Codespace

- Chạy mỗi script Intern hai lần liên tiếp. Cổng 8083 phục vụ trang Nginx. PostgreSQL kết nối được qua cổng 5435 với CSDL và user baocao, dùng volume pgdata-csv.
- Dockerfile dùng jlink để đóng gói các mô-đun JRE 17 cần thiết. Image đo được 210.597.575 byte và chạy với UID 1001. Kiểm tra trong image xác nhận có Java 17 và không có javac hoặc Gradle. Với profile local, /actuator/health trả UP.
- Compose chạy ở cổng mẫu 8088, với ứng dụng và PostgreSQL đều báo UP. Tạo sản phẩm qua API, chạy docker compose down rồi docker compose up -d, và tìm lại đúng sản phẩm theo ID và tên. Dùng thêm bộ tên CSDL, user, mật khẩu và cổng 18088 khác giá trị mẫu để kiểm tra ánh xạ biến môi trường.
- GitHub Actions tạo artifact shoplite-build trong lần CI Pha 2 đã liên kết ở trên.

### Báo cáo sự cố hệ thống junior/ (4.3.1)

Các dòng dưới đây ghi chẩn đoán từ cấu hình hiện tại và cách kiểm chứng sau khi sửa. Cấu hình Junior chưa được sửa trong lượt này.

| Hiện tượng quan sát được hoặc dự kiến | Nguyên nhân trong cấu hình | Cách sửa đề xuất | Kiểm chứng sau khi sửa |
|---|---|---|---|
| Build API sẽ tìm sai thư mục | Build context ./app được tính từ junior/ | Trỏ build context tới ../app | Chạy docker compose -f junior/docker-compose.yml build api |
| API sẽ không kết nối PostgreSQL | API và DB không chung mạng, DB_PORT đang là 5433 | Cho API dùng chung mạng data với PostgreSQL và nối tới postgres:5432 | Xem docker compose -f junior/docker-compose.yml logs api postgres và health qua gateway |
| Cổng 8090 chưa trả HTTP trong Codespace. Cấu hình ánh xạ lệch cổng lắng nghe | Compose chuyển tiếp tới 8080 trong container Nginx, trong khi default.conf lắng nghe 80 | Ánh xạ cổng 8090 của host tới 80 trong gateway | Gọi curl -i http://localhost:8090/api/products, kỳ vọng HTTP 200 |
| API có thể khởi động trước khi PostgreSQL sẵn sàng | depends_on dạng danh sách và chưa có healthcheck | Kiểm tra PostgreSQL qua TCP, cho API đợi service_healthy, rồi thêm healthcheck API | Dùng Compose với project thử và volume trống, xem hai trạng thái healthy và RestartCount của API bằng docker inspect |
| DB_PASSWORD cần được nạp từ file môi trường Junior | Compose nội suy DB_PASSWORD, còn .env gốc dùng PG_PASSWORD | Tạo junior/.env từ junior/.env.example và dùng --env-file junior/.env khi chạy từ thư mục gốc | Chạy docker compose --env-file junior/.env -f junior/docker-compose.yml config --quiet và gọi /actuator/health qua cổng 8090 |

### Báo cáo sự cố pipeline phát hành (4.3.2)

Các lỗi dưới đây được đọc từ release.yml. Chưa có run release để kiểm chứng hay công bố image GHCR.

| Hiện tượng dự kiến | Nguyên nhân trong workflow | Cách sửa đề xuất | Kiểm chứng sau khi sửa |
|---|---|---|---|
| Job không được cấp runner | ubuntu-lastest sai chính tả | Dùng ubuntu-latest | Xem job được cấp runner trong tab Actions khi push một tag deploy-* hợp lệ |
| Bước test không tìm thấy Gradle wrapper | Workflow chạy ./gradlew từ gốc, wrapper nằm trong app/ | Đặt working-directory của bước test thành app | Xem bước Test và kết quả Gradle trong log Actions |
| Đăng nhập hoặc push image có thể thất bại | Registry login là ghcr.com, tên owner chưa chuẩn hoá chữ thường và job chưa khai báo packages: write | Dùng ghcr.io, chuẩn hoá owner và cấp quyền contents: read, packages: write cho job publish | Kiểm tra log login/push rồi chạy docker pull từ phiên chưa đăng nhập sau khi package được đặt public |
| Build action không tìm đúng Dockerfile | context là ./app nhưng file chỉ là Dockerfile | Chỉ rõ file ./app/Dockerfile | Xem bước build và chạy image với SPRING_PROFILES_ACTIVE=local, rồi gọi /actuator/health |

### Nhật ký dùng AI (4.3.3)

| Bạn hỏi AI điều gì | AI gợi ý gì | Giữ, sửa hoặc bỏ và vì sao |
|---|---|---|
| Đọc đề và đối chiếu repo với Codespace hiện tại | Kiểm tra git status, tag trên origin, gh run list, docker ps và phản hồi trên các cổng | Giữ kết quả quan sát được. Phần chấm mốc 1 chờ dữ liệu của hệ thống khảo thí |
| Hoàn thiện 4.1 và 4.2 trong Pha 2 | AI trực tiếp sửa script, Dockerfile, Compose và CI trong Codespace. CI dùng Java 17, Gradle cache và artifact shoplite-build | Giữ cấu hình theo đề. Bỏ cách xoá rồi tạo lại PostgreSQL vì lần xác minh đầu làm gián đoạn khởi tạo. Giữ cách khởi động lại hoặc dùng tiếp container có cùng tên |
| Ghi báo cáo sự cố và nhật ký cho 4.3.3 | AI liệt kê cấu hình sai, nguyên nhân và lệnh cần dùng để kiểm chứng Junior và release | Giữ các chẩn đoán có căn cứ trong repo. Các mục chưa chạy được ghi là đề xuất và chưa xác nhận |
