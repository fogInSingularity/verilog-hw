#include <linux/module.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>
#include <linux/sizes.h>
#include <linux/slab.h>
#include <linux/uaccess.h>
#include <linux/vmalloc.h>

#include "cmds.h"

static int check_alloc(bool is_kmalloc, size_t size)
{
    void *ptr;

    if (is_kmalloc) {
        if (size > KMALLOC_MAX_SIZE)
            return -ENOMEM;

        ptr = kmalloc(size, GFP_KERNEL_ACCOUNT);
    } else {
        ptr = vmalloc(size);
    }

    if (!ptr)
        return -ENOMEM;

    kvfree(ptr);
    return 0;
}

static long alloc_ioctl(struct file *filp, unsigned int cmd, unsigned long arg)
{
    unsigned long long size;

    if (copy_from_user(&size, (void __user *)arg, sizeof(size)))
        return -EFAULT;
    if (size == 0)
        return -EINVAL;

    return check_alloc(cmd == CHECK_KMALLOC, size);
}

static const struct file_operations alloc_ops = {
    .owner = THIS_MODULE,
    .unlocked_ioctl = alloc_ioctl,
    .compat_ioctl = compat_ptr_ioctl,
};

static struct miscdevice alloc_dev = {
    .minor = MISC_DYNAMIC_MINOR,
    .name = KBUILD_MODNAME,
    .fops = &alloc_ops,
    .mode = 0444, // Read only
};

static int __init alloc_init(void)
{
    return misc_register(&alloc_dev);
}

static void __exit alloc_exit(void)
{
    misc_deregister(&alloc_dev);
}

module_init(alloc_init);
module_exit(alloc_exit);

MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("");
