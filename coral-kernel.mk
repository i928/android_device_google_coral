# CORAL_KERNEL selects the kernel for both the board config (kernel
# source/config/dtb) and the product config (files that name msm-4.19 vs
# msm-4.14 sysfs nodes). 4.19 = kernel/google/msm-4.19 (shared with
# crosshatch), 4.14 = kernel/google/msm-4.14 (floral_defconfig).
# Default stays 4.14 until floral boots on msm-4.19.
CORAL_KERNEL ?= 4.14
