defconfig_path=arch/arm64/configs/gki_defconfig # No need to edit
defconfig=gki_defconfig # No need to edit
fast_path=$GITHUB_WORKSPACE/gki # This where kernelsource saved
helper=${branch_kernel#*-} # No need to edit
compile_type=${helper%%-*} # No need to edit
 #USE OWN SOURCE KERNEL
link_ur_kernel=https://github.com/aosp-mirror-neo/kernel_common.git #Must be edited
branch_ur_kernel=android15-6.6-lts #Must be edited
#ksu option
use_ksu=y

git clone -b $branch_ur_kernel --depth=1 $link_ur_kernel common ;wait

cd common
if [ "$use_ksu" = "y" ]; then
#KSU DRIVER
curl -LSs "https://raw.githubusercontent.com/Baka-SU/BakaSU/refs/heads/main/kernel/setup.sh" | bash
#KSU ACTIVATION
echo "CONFIG_KSU=y" >> $defconfig_path
#verification ksu
cat $defconfig_path | grep CONFIG_KSU=y
fi

wget https://github.com/deryardi73/gki_kernel/commit/838f86e5ef447a76bbb27815608efc573a33bc75.patch
patch -p1 < 838f86e5ef447a76bbb27815608efc573a33bc75.patch
wget https://github.com/deryardi73/gki_kernel/commit/0f74457fc31bccee9cd3003a3729b84535c1c1f0.patch
patch -p1 < 0f74457fc31bccee9cd3003a3729b84535c1c1f0.patch

#Compile
make ARCH=arm64 LLVM=1 LLVM_IAS=1 O=out gki_defconfig && make ARCH=arm64 LLVM=1 LLVM_IAS=1 O=out -j$(nproc --all)
