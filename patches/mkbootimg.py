#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
打包 Android boot image v2 —— 小米 Redmi Note 9 Pro 5G (gauguin / SM7225)

参数来源：pmaports device-xiaomi-gauguin/deviceinfo
  header_version=2, pagesize=4096
  kernel_offset=0x00008000, ramdisk_offset=0x01000000
  second_offset=0x00000000, tags_offset=0x00000100, dtb_offset=0x01f00000

用法：
  python3 mkbootimg.py --kernel Image --ramdisk initramfs.cpio.gz \
      --dtb sm7225-xiaomi-gauguin.dtb --cmdline "..." -o boot.img
"""
import argparse
import hashlib
import struct

PAGE = 4096
KERNEL_ADDR = 0x00008000
RAMDISK_ADDR = 0x01000000
SECOND_ADDR = 0x00000000
TAGS_ADDR = 0x00000100
DTB_ADDR = 0x01F00000
HEADER_SIZE_V1 = 1648


def pad(data, page=PAGE):
    rem = len(data) % page
    return data if rem == 0 else data + b"\x00" * (page - rem)


def build_bootimg(kernel, ramdisk, dtb, cmdline, name=b"gauguin"):
    kernel_addr = KERNEL_ADDR
    ramdisk_addr = RAMDISK_ADDR
    second_addr = SECOND_ADDR
    tags_addr = TAGS_ADDR
    dtb_addr = DTB_ADDR

    cmdline = cmdline.encode()[:511]
    cmdline += b"\x00" * (512 - len(cmdline))

    # boot image id: sha1(kernel + kernel_size + ramdisk + ramdisk_size + second + second_size)
    h = hashlib.sha1()
    h.update(kernel)
    h.update(struct.pack("<I", len(kernel)))
    h.update(ramdisk)
    h.update(struct.pack("<I", len(ramdisk)))
    h.update(struct.pack("<I", 0))  # no second stage
    digest = h.digest()
    img_id = digest + b"\x00" * (32 - len(digest))

    hdr = b"ANDROID!"
    hdr += struct.pack("<I", len(kernel))
    hdr += struct.pack("<I", kernel_addr)
    hdr += struct.pack("<I", len(ramdisk))
    hdr += struct.pack("<I", ramdisk_addr)
    hdr += struct.pack("<I", 0)              # second_size
    hdr += struct.pack("<I", second_addr)
    hdr += struct.pack("<I", tags_addr)
    hdr += struct.pack("<I", PAGE)
    hdr += struct.pack("<I", 2)              # header_version
    hdr += struct.pack("<I", 0)              # os_version
    hdr += name.ljust(16, b"\x00")[:16]
    hdr += cmdline
    hdr += img_id
    hdr += b"\x00" * 1024                    # extra_cmdline
    hdr += struct.pack("<I", 0)              # recovery_dtbo_size
    hdr += struct.pack("<Q", 0)              # recovery_dtbo_offset
    hdr += struct.pack("<I", HEADER_SIZE_V1) # header_size
    hdr += struct.pack("<I", len(dtb))       # dtb_size
    hdr += struct.pack("<Q", dtb_addr)       # dtb_addr

    assert len(hdr) == 1660, len(hdr)

    out = pad(hdr)
    if kernel:
        out += pad(kernel)
    if ramdisk:
        out += pad(ramdisk)
    if dtb:
        out += pad(dtb)
    return out


def main():
    ap = argparse.ArgumentParser(description="gauguin boot image v2 packer")
    ap.add_argument("--kernel", required=True)
    ap.add_argument("--ramdisk", required=True)
    ap.add_argument("--dtb", required=True)
    ap.add_argument("--cmdline", default="")
    ap.add_argument("-o", "--output", required=True)
    args = ap.parse_args()

    kernel = open(args.kernel, "rb").read()
    ramdisk = open(args.ramdisk, "rb").read()
    dtb = open(args.dtb, "rb").read()

    img = build_bootimg(kernel, ramdisk, dtb, args.cmdline)
    with open(args.output, "wb") as f:
        f.write(img)
    print("kernel : %d bytes" % len(kernel))
    print("ramdisk: %d bytes" % len(ramdisk))
    print("dtb    : %d bytes" % len(dtb))
    print("boot.img: %d bytes -> %s" % (len(img), args.output))


if __name__ == "__main__":
    main()
