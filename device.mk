define Device/jbonecloud_r101i
  DEVICE_VENDOR := JBoneCloud
  DEVICE_MODEL := R101i FW28 (experimental)
  IMAGE_SIZE := 16000k
  DEVICE_PACKAGES := kmod-usb2 kmod-usb-ohci kmod-usb-serial-option kmod-usb-acm kmod-usb-net-rndis kmod-usb-net-cdc-ether kmod-usb-net-cdc-ncm kmod-usb-net-qmi-wwan kmod-usb-net-cdc-mbim usbutils picocom
endef
TARGET_DEVICES += jbonecloud_r101i
