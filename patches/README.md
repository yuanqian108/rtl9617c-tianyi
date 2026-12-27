# patches/ —— 覆盖上游源码树的文件

prepare-config.sh 会把这里的文件按相对路径拷到 $SRC 下（不是 git patch，是整文件覆盖）。

当前只有一个：
- target/linux/taurus/image/Makefile
  - 来自 crysister/rtl9617c-immortalwrt master 的 target/linux/taurus/image/Makefile
  - 只改了一处：RTL9617C_COMMON_PACKAGES 里去掉 rtl9617c-pon-control（彻底不要 PON）
  - 如上游该文件有变（新增机型等），需要重新同步这份拷贝
