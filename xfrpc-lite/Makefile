#
# xfrpc 5.11.1004 - lightweight C frp client for OpenWrt
#

include $(TOPDIR)/rules.mk

PKG_NAME:=xfrpc-lite
PKG_VERSION:=5.11.1004
PKG_RELEASE:=1

PKG_SOURCE:=xfrpc-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/liudf0716/xfrpc/tar.gz/2b00441f21b6?
PKG_HASH:=250afbe50685c8c0ff763bf240c0dda4307d864720105ec1303348f77156c948
PKG_BUILD_DIR:=$(BUILD_DIR)/xfrpc-$(PKG_VERSION)

PKG_MAINTAINER:=CodeBuddy
PKG_LICENSE:=GPL-3.0-or-later
PKG_LICENSE_FILES:=LICENSE

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

define Package/xfrpc-lite
  SUBMENU:=Web Servers/Proxies
  SECTION:=net
  CATEGORY:=Network
  DEPENDS:=+zlib +libjson-c +libevent2 +libevent2-openssl +libopenssl
  TITLE:=xfrpc - lightweight C frp client (TOML/https2http)
  URL:=https://github.com/liudf0716/xfrpc
endef

define Package/xfrpc-lite/description
  Lightweight C frp client with TOML config, https2http plugin and wireProtocol v2 support.
endef

# Force OpenSSL backend (wolfSSL not packaged); disable QUIC to keep deps small.
CMAKE_OPTIONS += \
	-DUSE_WOLFSSL=OFF \
	-DENABLE_QUIC=OFF \
	-DENABLE_SANITIZER=OFF

define Package/xfrpc-lite/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/xfrpc $(1)/usr/bin/xfrpc
	# export raw binary to mounted workspace for CI artifact pickup
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/xfrpc /feed/xfrpc-mipsel.raw
endef

$(eval $(call BuildPackage,xfrpc-lite))
