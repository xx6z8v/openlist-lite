#
# OpenList Lite - trimmed OpenList for OpenWrt (CDN frontend, UPX compressed)
#

include $(TOPDIR)/rules.mk

PKG_NAME:=openlist-lite
PKG_VERSION:=4.2.10
PKG_RELEASE:=1

PKG_SOURCE:=openlist-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/OpenListTeam/OpenList/tar.gz/v$(PKG_VERSION)?
PKG_HASH:=4e45a675ee4719a98038a64f0f2095bd82146bb7342466f42d2407f5d3e701f7

PKG_BUILD_DIR:=$(BUILD_DIR)/OpenList-$(PKG_VERSION)

PKG_LICENSE:=AGPL-3.0
PKG_LICENSE_FILE:=LICENSE
PKG_MAINTAINER:=CodeBuddy Lite Build

PKG_BUILD_DEPENDS:=golang/host
PKG_BUILD_PARALLEL:=1
PKG_USE_MIPS16:=0
PKG_BUILD_FLAGS:=no-mips16

GO_PKG:=github.com/OpenListTeam/OpenList
GO_PKG_LDFLAGS:= \
	-X '$(GO_PKG)/v4/internal/conf.BuiltAt=$(shell date '+%Y-%m-%d %H:%M:%S %z')' \
	-X '$(GO_PKG)/v4/internal/conf.Version=v$(PKG_VERSION)-lite (OpenWrt $(ARCH_PACKAGES))' \
	-X '$(GO_PKG)/v4/internal/conf.WebVersion=v$(PKG_VERSION)'
GO_PKG_EXCLUDES:=drivers/lark

include $(INCLUDE_DIR)/package.mk
include $(TOPDIR)/feeds/packages/lang/golang/golang-package.mk

define Package/openlist-lite
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=OpenList (trimmed, CDN frontend)
  URL:=https://github.com/OpenListTeam/OpenList
  DEPENDS:=$(GO_ARCH_DEPENDS) +ca-bundle
endef

define Package/openlist-lite/description
  Trimmed OpenList build: selected drivers only, no embedded frontend (uses CDN lite), UPX compressed.
endef

define Build/Prepare
	$(call Build/Prepare/Default)
	$(INSTALL_DIR) $(PKG_BUILD_DIR)/public/dist
	$(SHELL) $(CURDIR)/trim.sh $(PKG_BUILD_DIR)
endef

define Package/openlist-lite/install
	$(call GoPackage/Package/Install/Bin,$(PKG_INSTALL_DIR))
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/OpenList $(1)/usr/bin/openlist
	# Export the raw binary to the mounted workspace so CI can pick it up.
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/OpenList /feed/openlist-lite-mipsel.raw
endef

$(eval $(call BuildPackage,openlist-lite))
