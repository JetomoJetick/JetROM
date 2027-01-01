.class public Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$CancelListener;
.super Ljava/lang/Object;
.implements Landroid/content/DialogInterface$OnClickListener;

.field public final synthetic this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;
.field public final synthetic val$enable:Z

.method public constructor <init>(Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;Z)V
    .locals 0

    iput-object p1, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$CancelListener;->this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;

    iput-boolean p2, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$CancelListener;->val$enable:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 0

    iget-object p1, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$CancelListener;->this$0:Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;

    iget-object p1, p1, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController;->mPreference:Landroidx/preference/SecSwitchPreference;

    if-eqz p1, :cond_0

    iget-boolean p0, p0, Lio/mesalabs/unica/settings/extra/FullAodPreferenceController$CancelListener;->val$enable:Z

    xor-int/lit8 p0, p0, 0x1

    invoke-virtual {p1, p0}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    :cond_0
    return-void
.end method
