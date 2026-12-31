# Compile open-source lake_dtbo.dts from kernel/xiaomi/lake into Android dt_table image (page=2048) + AVB footer
LAKE_DTBO_DTS := $(TARGET_KERNEL_SOURCE)/dts/lake_dtbo.dts
LAKE_MKDTBOIMG := $(TARGET_KERNEL_SOURCE)/scripts/mkdtboimg.py
LAKE_DTBO_DTB := $(PRODUCT_OUT)/obj/DTBO_OBJ/lake_dtbo.dtb

ifdef BOARD_PREBUILT_DTBOIMAGE
$(BOARD_PREBUILT_DTBOIMAGE): $(LAKE_DTBO_DTS) $(LAKE_MKDTBOIMG)
	@mkdir -p $(dir $@) $(dir $(LAKE_DTBO_DTB))
	@DTC=$(PRODUCT_OUT)/obj/KERNEL_OBJ/scripts/dtc/dtc; \
	if [ ! -x "$$DTC" ]; then DTC=$(HOST_OUT_EXECUTABLES)/dtc; fi; \
	echo "Compiling $(LAKE_DTBO_DTS) with $$DTC..."; \
	"$$DTC" -@ -I dts -O dtb -o $(LAKE_DTBO_DTB) $(LAKE_DTBO_DTS)
	python3 $(LAKE_MKDTBOIMG) $@ $(LAKE_DTBO_DTB)
	@echo "Built open-source DTBO for Makefile AVB signing: $@"
else
$(INSTALLED_DTBOIMAGE_TARGET): $(LAKE_DTBO_DTS) $(LAKE_MKDTBOIMG) $(AVBTOOL)
	@mkdir -p $(dir $(LAKE_DTBO_DTB))
	@DTC=$(PRODUCT_OUT)/obj/KERNEL_OBJ/scripts/dtc/dtc; \
	if [ ! -x "$$DTC" ]; then DTC=$(HOST_OUT_EXECUTABLES)/dtc; fi; \
	echo "Compiling $(LAKE_DTBO_DTS) with $$DTC..."; \
	"$$DTC" -@ -I dts -O dtb -o $(LAKE_DTBO_DTB) $(LAKE_DTBO_DTS)
	python3 $(LAKE_MKDTBOIMG) $@ $(LAKE_DTBO_DTB)
	$(AVBTOOL) add_hash_footer --image $@ --partition_size $(BOARD_DTBOIMG_PARTITION_SIZE) --partition_name dtbo
	@echo "Built open-source AVB-signed DTBO: $@"
endif
