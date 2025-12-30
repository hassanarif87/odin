cc_binary(
    name = "main",
    srcs = ["main.cpp"],
    deps = ["@ipopt//:ipopt", "@eigen//:eigen", ":mylib"],  # refers to the new_local_repository target
)

cc_library(
    name = "mylib",
    srcs = ["MyNLP.cpp"],
    hdrs = ["MyNLP.hpp"],
    deps = ["@ipopt//:ipopt", "@eigen//:eigen"],
)