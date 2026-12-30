require tests/integral_test

function check_number(written, read : string) {
    check_equal(test_buffer_roundtrip_i64(written), read, "{written} read back")
}

[export]
function run_test() {
    check_number("0", "0/0")
    check_number("1", "1/1")
    check_number("-1", "-1/18446744073709551615")
    check_number("1099511627776", "1099511627776/1099511627776")
    check_number("123456789012345678", "123456789012345678/123456789012345678")
    check_number("-9000000000000000000", "-9000000000000000000/9446744073709551616")
}
