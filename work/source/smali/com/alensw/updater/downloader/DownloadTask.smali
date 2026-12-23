.class public Lcom/alensw/updater/downloader/DownloadTask;
.super Landroid/os/AsyncTask;
.source "DownloadTask.java"


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Landroid/os/AsyncTask<",
        "Ljava/lang/String;",
        "Ljava/lang/Integer;",
        "Ljava/lang/String;",
        ">;"
    }
.end annotation


# instance fields
.field private filepath:Ljava/lang/String;

.field private final mPDialog:Landroid/app/ProgressDialog;

.field private mWakeLock:Landroid/os/PowerManager$WakeLock;

.field private final weakContext:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/content/Context;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 3
    .param p1, "context"    # Landroid/content/Context;

    .line 31
    invoke-direct {p0}, Landroid/os/AsyncTask;-><init>()V

    .line 32
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->weakContext:Ljava/lang/ref/WeakReference;

    .line 33
    new-instance v0, Landroid/app/ProgressDialog;

    invoke-direct {v0, p1}, Landroid/app/ProgressDialog;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    .line 35
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    iget-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->weakContext:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/content/Context;

    invoke-virtual {v1}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    const v2, 0x7f0a011e

    invoke-virtual {v1, v2}, Landroid/content/res/Resources;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setMessage(Ljava/lang/CharSequence;)V

    .line 36
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setIndeterminate(Z)V

    .line 37
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setProgressStyle(I)V

    .line 38
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setCancelable(Z)V

    .line 39
    move-object v0, p0

    .line 40
    .local v0, "me":Lcom/alensw/updater/downloader/DownloadTask;
    iget-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    new-instance v2, Lcom/alensw/updater/downloader/DownloadTask$1;

    invoke-direct {v2, p0, v0}, Lcom/alensw/updater/downloader/DownloadTask$1;-><init>(Lcom/alensw/updater/downloader/DownloadTask;Lcom/alensw/updater/downloader/DownloadTask;)V

    invoke-virtual {v1, v2}, Landroid/app/ProgressDialog;->setOnCancelListener(Landroid/content/DialogInterface$OnCancelListener;)V

    .line 46
    return-void
.end method


# virtual methods
.method protected bridge synthetic doInBackground([Ljava/lang/Object;)Ljava/lang/Object;
    .locals 0

    .line 24
    check-cast p1, [Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/alensw/updater/downloader/DownloadTask;->doInBackground([Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method protected varargs doInBackground([Ljava/lang/String;)Ljava/lang/String;
    .locals 17
    .param p1, "sUrl"    # [Ljava/lang/String;

    .line 50
    move-object/from16 v1, p0

    const/4 v2, 0x0

    .line 51
    .local v2, "input":Ljava/io/InputStream;
    const/4 v3, 0x0

    .line 52
    .local v3, "output":Ljava/io/OutputStream;
    const/4 v4, 0x0

    .line 54
    .local v4, "connection":Ljava/net/HttpURLConnection;
    :try_start_0
    new-instance v0, Ljava/net/URL;

    const/4 v5, 0x0

    aget-object v6, p1, v5

    invoke-direct {v0, v6}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    move-object v6, v0

    .line 55
    .local v6, "url":Ljava/net/URL;
    invoke-virtual {v6}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    check-cast v0, Ljava/net/HttpURLConnection;

    move-object v4, v0

    .line 56
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->connect()V

    .line 58
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    const/16 v7, 0xc8

    if-eq v0, v7, :cond_3

    .line 59
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Server returned HTTP "

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v5, " "

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 60
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseMessage()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_3
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 91
    if-eqz v3, :cond_0

    .line 92
    :try_start_1
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    goto :goto_0

    .line 95
    :catch_0
    move-exception v0

    goto :goto_1

    .line 93
    :cond_0
    :goto_0
    if-eqz v2, :cond_1

    .line 94
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_0

    .line 96
    :cond_1
    nop

    .line 98
    :goto_1
    if-eqz v4, :cond_2

    .line 99
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 59
    :cond_2
    return-object v5

    .line 63
    :cond_3
    :try_start_2
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result v0

    move v7, v0

    .line 64
    .local v7, "fileLength":I
    const-string v0, "quickpic.apk"

    .line 65
    .local v0, "filename":Ljava/lang/String;
    aget-object v8, p1, v5

    const-string v9, ".apk"

    invoke-virtual {v8, v9}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v8
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_3
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    const/4 v9, 0x1

    const-string v10, "/"

    if-eqz v8, :cond_4

    .line 66
    :try_start_3
    aget-object v8, p1, v5

    aget-object v11, p1, v5

    invoke-virtual {v11, v10}, Ljava/lang/String;->lastIndexOf(Ljava/lang/String;)I

    move-result v11

    add-int/2addr v11, v9

    invoke-virtual {v8, v11}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v8

    move-object v0, v8

    goto :goto_2

    .line 65
    :cond_4
    move-object v8, v0

    .line 69
    .end local v0    # "filename":Ljava/lang/String;
    .local v8, "filename":Ljava/lang/String;
    :goto_2
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v11, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-static {v11}, Landroid/os/Environment;->getExternalStoragePublicDirectory(Ljava/lang/String;)Ljava/io/File;

    move-result-object v11

    invoke-virtual {v0, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v1, Lcom/alensw/updater/downloader/DownloadTask;->filepath:Ljava/lang/String;

    .line 71
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v0

    move-object v2, v0

    .line 72
    new-instance v0, Ljava/io/FileOutputStream;

    iget-object v10, v1, Lcom/alensw/updater/downloader/DownloadTask;->filepath:Ljava/lang/String;

    invoke-direct {v0, v10, v5}, Ljava/io/FileOutputStream;-><init>(Ljava/lang/String;Z)V

    move-object v3, v0

    .line 74
    const/16 v0, 0x1000

    new-array v0, v0, [B

    move-object v10, v0

    .line 75
    .local v10, "data":[B
    const-wide/16 v11, 0x0

    .line 77
    .local v11, "total":J
    :goto_3
    invoke-virtual {v2, v10}, Ljava/io/InputStream;->read([B)I

    move-result v0

    move v13, v0

    .local v13, "count":I
    const/4 v14, -0x1

    const/4 v15, 0x0

    if-eq v0, v14, :cond_9

    .line 78
    invoke-virtual/range {p0 .. p0}, Lcom/alensw/updater/downloader/DownloadTask;->isCancelled()Z

    move-result v0

    if-eqz v0, :cond_7

    .line 79
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 80
    nop

    .line 91
    nop

    .line 92
    :try_start_4
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    .line 93
    if-eqz v2, :cond_5

    .line 94
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_1

    .line 96
    :cond_5
    goto :goto_4

    .line 95
    :catch_1
    move-exception v0

    .line 98
    :goto_4
    if-eqz v4, :cond_6

    .line 99
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 80
    :cond_6
    return-object v15

    .line 82
    :cond_7
    int-to-long v14, v13

    add-long/2addr v11, v14

    .line 83
    if-lez v7, :cond_8

    .line 84
    :try_start_5
    new-array v0, v9, [Ljava/lang/Integer;

    const-wide/16 v14, 0x64

    mul-long/2addr v14, v11

    move-object/from16 v16, v10

    .end local v10    # "data":[B
    .local v16, "data":[B
    int-to-long v9, v7

    div-long/2addr v14, v9

    long-to-int v9, v14

    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    aput-object v9, v0, v5

    invoke-virtual {v1, v0}, Lcom/alensw/updater/downloader/DownloadTask;->publishProgress([Ljava/lang/Object;)V

    goto :goto_5

    .line 83
    .end local v16    # "data":[B
    .restart local v10    # "data":[B
    :cond_8
    move-object/from16 v16, v10

    .line 85
    .end local v10    # "data":[B
    .restart local v16    # "data":[B
    :goto_5
    move-object/from16 v9, v16

    .end local v16    # "data":[B
    .local v9, "data":[B
    invoke-virtual {v3, v9, v5, v13}, Ljava/io/OutputStream;->write([BII)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_3
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    move-object v10, v9

    const/4 v9, 0x1

    goto :goto_3

    .line 77
    .end local v9    # "data":[B
    .restart local v10    # "data":[B
    :cond_9
    move-object v9, v10

    .line 91
    .end local v6    # "url":Ljava/net/URL;
    .end local v7    # "fileLength":I
    .end local v8    # "filename":Ljava/lang/String;
    .end local v10    # "data":[B
    .end local v11    # "total":J
    .end local v13    # "count":I
    nop

    .line 92
    :try_start_6
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    .line 93
    if-eqz v2, :cond_a

    .line 94
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_6
    .catch Ljava/io/IOException; {:try_start_6 .. :try_end_6} :catch_2

    .line 96
    :cond_a
    goto :goto_6

    .line 95
    :catch_2
    move-exception v0

    .line 98
    :goto_6
    if-eqz v4, :cond_b

    .line 99
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 101
    :cond_b
    return-object v15

    .line 90
    :catchall_0
    move-exception v0

    move-object v5, v4

    move-object v4, v2

    move-object v2, v0

    goto :goto_9

    .line 87
    :catch_3
    move-exception v0

    move-object v5, v0

    .line 88
    .local v5, "e":Ljava/lang/Exception;
    :try_start_7
    invoke-virtual {v5}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v6
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    .line 91
    if-eqz v3, :cond_c

    .line 92
    :try_start_8
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    goto :goto_7

    .line 95
    :catch_4
    move-exception v0

    goto :goto_8

    .line 93
    :cond_c
    :goto_7
    if-eqz v2, :cond_d

    .line 94
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_8
    .catch Ljava/io/IOException; {:try_start_8 .. :try_end_8} :catch_4

    .line 96
    :cond_d
    nop

    .line 98
    :goto_8
    if-eqz v4, :cond_e

    .line 99
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 88
    :cond_e
    return-object v6

    .line 91
    .end local v2    # "input":Ljava/io/InputStream;
    .local v4, "input":Ljava/io/InputStream;
    .local v5, "connection":Ljava/net/HttpURLConnection;
    :goto_9
    if-eqz v3, :cond_f

    .line 92
    :try_start_9
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    goto :goto_a

    .line 95
    :catch_5
    move-exception v0

    goto :goto_b

    .line 93
    :cond_f
    :goto_a
    if-eqz v4, :cond_10

    .line 94
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_9
    .catch Ljava/io/IOException; {:try_start_9 .. :try_end_9} :catch_5

    .line 96
    :cond_10
    nop

    .line 98
    :goto_b
    if-eqz v5, :cond_11

    .line 99
    invoke-virtual {v5}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 100
    :cond_11
    throw v2
.end method

.method protected bridge synthetic onPostExecute(Ljava/lang/Object;)V
    .locals 0

    .line 24
    check-cast p1, Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/alensw/updater/downloader/DownloadTask;->onPostExecute(Ljava/lang/String;)V

    return-void
.end method

.method protected onPostExecute(Ljava/lang/String;)V
    .locals 3
    .param p1, "result"    # Ljava/lang/String;

    .line 126
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mWakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->release()V

    .line 127
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    invoke-virtual {v0}, Landroid/app/ProgressDialog;->dismiss()V

    .line 128
    if-eqz p1, :cond_0

    .line 129
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->weakContext:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/Context;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const v2, 0x7f0a011d

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x1

    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    goto :goto_0

    .line 131
    :cond_0
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->weakContext:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/Context;

    iget-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->filepath:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/alensw/updater/installer/ApkInstaller;->installApplication(Landroid/content/Context;Ljava/lang/String;)V

    .line 134
    :goto_0
    return-void
.end method

.method protected onPreExecute()V
    .locals 3

    .line 105
    invoke-super {p0}, Landroid/os/AsyncTask;->onPreExecute()V

    .line 106
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->weakContext:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/Context;

    const-string v1, "power"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    .line 107
    .local v0, "pm":Landroid/os/PowerManager;
    nop

    .line 108
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v1

    .line 107
    const/4 v2, 0x1

    invoke-virtual {v0, v2, v1}, Landroid/os/PowerManager;->newWakeLock(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;

    move-result-object v1

    iput-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->mWakeLock:Landroid/os/PowerManager$WakeLock;

    .line 109
    iget-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->mWakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v1}, Landroid/os/PowerManager$WakeLock;->acquire()V

    .line 111
    iget-object v1, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    invoke-virtual {v1}, Landroid/app/ProgressDialog;->show()V

    .line 113
    return-void
.end method

.method protected varargs onProgressUpdate([Ljava/lang/Integer;)V
    .locals 3
    .param p1, "progress"    # [Ljava/lang/Integer;

    .line 117
    invoke-super {p0, p1}, Landroid/os/AsyncTask;->onProgressUpdate([Ljava/lang/Object;)V

    .line 118
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setIndeterminate(Z)V

    .line 119
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    const/16 v2, 0x64

    invoke-virtual {v0, v2}, Landroid/app/ProgressDialog;->setMax(I)V

    .line 120
    iget-object v0, p0, Lcom/alensw/updater/downloader/DownloadTask;->mPDialog:Landroid/app/ProgressDialog;

    aget-object v1, p1, v1

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/app/ProgressDialog;->setProgress(I)V

    .line 122
    return-void
.end method

.method protected bridge synthetic onProgressUpdate([Ljava/lang/Object;)V
    .locals 0

    .line 24
    check-cast p1, [Ljava/lang/Integer;

    invoke-virtual {p0, p1}, Lcom/alensw/updater/downloader/DownloadTask;->onProgressUpdate([Ljava/lang/Integer;)V

    return-void
.end method
