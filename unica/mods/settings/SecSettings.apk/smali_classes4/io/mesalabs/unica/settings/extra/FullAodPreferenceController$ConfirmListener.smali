.class public Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$ConfirmListener;
.super Ljava/lang/Object;
.implements Landroid/content/DialogInterface$OnClickListener;

.field public final synthetic this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;
.field public final synthetic val$enable:Z

.method public constructor <init>(Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;Z)V
    .locals 0

    iput-object p1, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$ConfirmListener;->this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;

    iput-boolean p2, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$ConfirmListener;->val$enable:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 1

    iget-boolean p1, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$ConfirmListener;->val$enable:Z

    if-eqz p1, :cond_0

    const-string p2, "1"

    goto :goto_0

    :cond_0
    const-string p2, "0"

    :goto_0
    const-string v0, "persist.sys.jetrom.full_aod"

    invoke-static {v0, p2}, Landroid/os/SemSystemProperties;->set(Ljava/lang/String;Ljava/lang/String;)V

    iget-object p0, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$ConfirmListener;->this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;

    iget-object p2, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;->mPreference:Landroidx/preference/SecSwitchPreference;

    if-eqz p2, :cond_1

    invoke-virtual {p2, p1}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    :cond_1
    iget-object p0, p0, Lcom/android/settingslib/core/AbstractPreferenceController;->mContext:Landroid/content/Context;

    const-string p1, "activity"

    invoke-virtual {p0, p1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/ActivityManager;

    if-eqz p0, :cond_2

    const-string p1, "com.samsung.android.app.aodservice"

    invoke-virtual {p0, p1}, Landroid/app/ActivityManager;->forceStopPackage(Ljava/lang/String;)V

    const-string p1, "com.android.systemui"

    invoke-virtual {p0, p1}, Landroid/app/ActivityManager;->forceStopPackage(Ljava/lang/String;)V

    :cond_2
    return-void
.end method
