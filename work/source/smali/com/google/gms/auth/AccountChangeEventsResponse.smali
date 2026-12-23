.class public Lcom/google/gms/auth/AccountChangeEventsResponse;
.super Ljava/lang/Object;

# interfaces
.implements Lcom/google/gms/safeparcel/SafeParcelable;


# static fields
.field public static final a:Lcom/google/gms/auth/c;


# instance fields
.field final b:I

.field final c:Ljava/util/List;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    new-instance v0, Lcom/google/gms/auth/c;

    invoke-direct {v0}, Lcom/google/gms/auth/c;-><init>()V

    sput-object v0, Lcom/google/gms/auth/AccountChangeEventsResponse;->a:Lcom/google/gms/auth/c;

    return-void
.end method

.method constructor <init>(ILjava/util/List;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p1, p0, Lcom/google/gms/auth/AccountChangeEventsResponse;->b:I

    iput-object p2, p0, Lcom/google/gms/auth/AccountChangeEventsResponse;->c:Ljava/util/List;

    return-void
.end method


# virtual methods
.method public describeContents()I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method

.method public writeToParcel(Landroid/os/Parcel;I)V
    .locals 0

    invoke-static {p0, p1, p2}, Lcom/google/gms/auth/c;->a(Lcom/google/gms/auth/AccountChangeEventsResponse;Landroid/os/Parcel;I)V

    return-void
.end method
