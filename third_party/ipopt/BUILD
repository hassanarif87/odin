cc_library(
    name = "ipopt",
    hdrs = glob(["include/coin-or/*.hpp", "include/coin-or/*.h"]),
    includes = ["include/coin-or"],
    srcs = [],
    linkopts = ["-L/opt/ipopt/lib", "-lipopt"],
    visibility = ["//visibility:public"],
)
