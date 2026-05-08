(module
  ;; the year is leap if:
  ;; - and
  ;;   - 0 == (year % 4)
  ;;   - or
  ;;     - 0 != (year % 100)
  ;;     - 0 == (year % 400)
  ;;
  ;; - or
  ;;   - (0 == (year%4)) && (0 != year%100)
  ;;   - (0 == (year%4)) && (0 == year%400)
  ;;
  ;; when 0 == (year%4)
  ;; - 100 = 25*4
  ;; - 0 == (year%100) if and only if 0 == (year % 25)
  ;;
  ;; when 0 == (year%25)
  ;; - 400 = 25*16
  ;; - 0 == (year%400) if and only if 0 == (year%16)
  ;;
  ;; 25M = 1 (mod 65536)
  ;;
  ;; 25x + 65536y = 1
  ;;
  ;; 65536 / 25.0 = 2621.440
  ;; 65536 = 2621*(25) + (11)
  ;; 25 = 2*(11) + (3)
  ;; 11 = 3*(3) + (2)
  ;; 3 = 1*(2) + 1
  ;;
  ;; 1 = 3-1*2
  ;;   = 3-1*(11-3*3) = 3-11+3*3 = 4*3-11
  ;;   = 4*(25-2*11) - 11 = 4*25 - 8*11 - 11 = 4*25 - 9*11
  ;;   = 4*25 - 9*(65536-2621*25)
  ;;   = 4*25 - 9*65536 + 9*2621*25
  ;;   = (4+9*2621)*25 - 9*65536
  ;;   = 23593*25 - 9*65536
  ;; x=23593(modular inverse of 25)
  ;; y=9
  ;;
  ;; 25*23593 + 65536*9 = 1
  ;; 25*23593/65536 = 9 + 1
  ;;
  ;; 9999/25 = 399.96
  ;;
  ;; (year*23593) & 0xffff <= 399 if the year is multiple of 25

  (func $isleap (export "isleap") (param $year1to9999 i32) (result i32)
    (local $imo4 i32)
    (local $imo16 i32)
    (local $imo25 i32)

    (local $inmo100 i32)
    (local $imo400 i32)

    ;; check if the year is multiple of 4
    local.get $year1to9999
    i32.const 3
    i32.and
    i32.eqz
    local.set $imo4

    ;; check if the year is multiple of 16
    local.get $year1to9999
    i32.const 15
    i32.and
    i32.eqz
    local.set $imo16

    ;; check if the year is NOT multiple of 25
    local.get $year1to9999
    i32.const 23593
    i32.mul
    i32.const 0xffff
    i32.and
    i32.const 399
    i32.le_u
    local.tee $imo25

    local.get $imo4
    i32.and
    i32.eqz
    local.set $inmo100

    local.get $imo25
    local.get $imo16
    i32.and
    local.tee $imo400

    local.get $inmo100
    i32.or
    local.get $imo4
    i32.and

    ;; imo4 imo16 imo25 inmo25 imo100 imo400 isleap description
    ;;    0     0     0 1      0      0      0      no
    ;;    0     0     0 1      0      0      0      no
    ;;    0     0     0 1      0      0      0      no
    ;;    0     0     0 1      0      0      0      no
    ;;    1     0     0 1      0      0      1      yes
    ;;    1     0     1 0      1      0      0      no
    ;;    1     1     0 1      0      0      1      yes
    ;;    1     1     1 0      1      1      1      yes
  )
)
