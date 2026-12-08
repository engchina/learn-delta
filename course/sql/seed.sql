CREATE TABLE orders (
  id INT, shop STRING, amount INT
) USING DELTA;
INSERT INTO orders VALUES
  (101, 'Kanda', 1200),
  (102, 'Ueno',   800),
  (103, 'Kanda', 2000);
