.PHONY: all flash flash-usb flash-ota run logs

CONFIG = furowash.yaml
# 460800bps では書き込みに失敗するため、最初から 115200bps で書き込む
UPLOAD_SPEED = 115200
USB_DEVICE = $(firstword $(wildcard /dev/cu.usbserial-*))

USB_OPTS = --device $(USB_DEVICE) --upload_speed $(UPLOAD_SPEED)
OTA_OPTS = --device OTA
# USB が接続されていれば USB、なければ OTA
AUTO_OPTS = $(if $(USB_DEVICE),$(USB_OPTS),$(OTA_OPTS))

all:
	@echo "Usage:"
	@echo "  make flash     ... 書き込む (USB が接続されていれば USB、なければ OTA)"
	@echo "  make flash-usb ... USB で書き込む"
	@echo "  make flash-ota ... OTA (Wi-Fi 経由) で書き込む"
	@echo "  make run       ... 書き込んでからログを表示する (esphome run と同じ)"
	@echo "  make logs      ... 書き込まずにログを表示する"

flash:
	esphome run $(CONFIG) $(AUTO_OPTS) --no-logs

flash-usb:
ifeq ($(USB_DEVICE),)
	$(error USB シリアルポート (/dev/cu.usbserial-*) が見つかりません)
endif
	esphome run $(CONFIG) $(USB_OPTS) --no-logs

flash-ota:
	esphome run $(CONFIG) $(OTA_OPTS) --no-logs

run:
	esphome run $(CONFIG) $(AUTO_OPTS)

logs:
	esphome logs $(CONFIG) $(if $(USB_DEVICE),--device $(USB_DEVICE),$(OTA_OPTS))
