# CORAL_KERNEL selects the floral kernel for the board config (kernel source,
# config, dtb/dtbo images). 4.14 = kernel/google/msm-4.14 (floral_defconfig),
# 4.19 = CORAL_KERNEL_SOURCE (default kernel/google/msm-4.19, shared with
# crosshatch; it needs the lineage-24.0_pr-b1c1-coral* commits).
# The product side needs no switch: the power config and sepolicy carry both
# kernels' sysfs names.
CORAL_KERNEL ?= 4.14
CORAL_KERNEL_SOURCE ?= kernel/google/msm-4.19
