test_that("caso clinico comun se ejecuta", {
  skip("TODO: implementar")
  res <- epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)
  expect_true(!is.null(res))
})

test_that("argumentos invalidos dan error", {
  skip("TODO: implementar")
  expect_error(epi2x2(-1, 2, 3, 4))
  expect_error(epi2x2("a", 2, 3, 4))
  expect_error(epi2x2(1.5, 2, 3, 4))
  expect_error(epi2x2(NA, 2, 3, 4))
})
