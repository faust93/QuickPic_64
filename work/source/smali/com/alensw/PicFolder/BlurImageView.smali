.class public Lcom/alensw/PicFolder/BlurImageView;
.super Landroid/widget/ImageView;
.source "BlurImageView.java"


# static fields
.field static ALPHA:I = 0x0

.field private static final DEBUG:Z = true

.field static DIVIDE:F = 0.0f

.field static RADIUS:I = 0x0

.field private static final TAG:Ljava/lang/String; = "BlurImageView"

.field static wallpaperManager:Landroid/app/WallpaperManager;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .prologue
    .line 23
    const/4 v0, 0x6

    sput v0, Lcom/alensw/PicFolder/BlurImageView;->RADIUS:I

    .line 24
    const/high16 v0, 0x40f00000    # 7.5f

    sput v0, Lcom/alensw/PicFolder/BlurImageView;->DIVIDE:F

    .line 25
    const/16 v0, 0x32

    sput v0, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    .line 27
    const/4 v0, 0x0

    sput-object v0, Lcom/alensw/PicFolder/BlurImageView;->wallpaperManager:Landroid/app/WallpaperManager;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 0
    .param p1, "context"    # Landroid/content/Context;

    .prologue
    .line 41
    invoke-direct {p0, p1}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    .line 43
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 4
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "attrs"    # Landroid/util/AttributeSet;

    .prologue
    .line 34
    invoke-direct {p0, p1, p2}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 35
    invoke-static {p1}, Landroid/app/WallpaperManager;->getInstance(Landroid/content/Context;)Landroid/app/WallpaperManager;

    move-result-object v0

    sput-object v0, Lcom/alensw/PicFolder/BlurImageView;->wallpaperManager:Landroid/app/WallpaperManager;

    .line 37
    sget-object v0, Lcom/alensw/PicFolder/BlurImageView;->wallpaperManager:Landroid/app/WallpaperManager;

    invoke-virtual {v0}, Landroid/app/WallpaperManager;->getBitmap()Landroid/graphics/Bitmap;

    move-result-object v0

    sget v1, Lcom/alensw/PicFolder/BlurImageView;->RADIUS:I

    sget v2, Lcom/alensw/PicFolder/BlurImageView;->DIVIDE:F

    sget v3, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    invoke-virtual {p0, v0, v1, v2, v3}, Lcom/alensw/PicFolder/BlurImageView;->setBlurImageBitmap(Landroid/graphics/Bitmap;IFI)V

    .line 38
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V
    .locals 0
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "attrs"    # Landroid/util/AttributeSet;
    .param p3, "defStyle"    # I

    .prologue
    .line 29
    invoke-direct {p0, p1, p2, p3}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    .line 31
    return-void
.end method


# virtual methods
.method public jFastblur(Landroid/content/Context;Landroid/graphics/Bitmap;IFI)Landroid/graphics/Bitmap;
    .locals 49
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "sentBitmap"    # Landroid/graphics/Bitmap;
    .param p3, "radius"    # I
    .param p4, "divide"    # F
    .param p5, "alpha"    # I

    .prologue
    .line 139
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v38

    .line 170
    .local v38, "start":J
    const/16 v42, 0x0

    .line 171
    .local v42, "width":I
    const/16 v24, 0x0

    .line 174
    .local v24, "height":I
    const/16 v4, 0x60

    invoke-virtual/range {p2 .. p2}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v6

    invoke-virtual/range {p2 .. p2}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v7

    div-int/lit8 v7, v7, 0x60

    div-int/2addr v6, v7

    const/4 v7, 0x1

    move-object/from16 v0, p2

    invoke-static {v0, v4, v6, v7}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object v2

    .line 180
    .local v2, "bitmap":Landroid/graphics/Bitmap;
    const/4 v4, 0x1

    move/from16 v0, p3

    if-ge v0, v4, :cond_0

    .line 181
    const/4 v2, 0x0

    .line 381
    .end local v2    # "bitmap":Landroid/graphics/Bitmap;
    :goto_0
    return-object v2

    .line 184
    .restart local v2    # "bitmap":Landroid/graphics/Bitmap;
    :cond_0
    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v5

    .line 185
    .local v5, "w":I
    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v9

    .line 187
    .local v9, "h":I
    mul-int v4, v5, v9

    new-array v3, v4, [I

    .line 188
    .local v3, "pix":[I
    const-string v4, "pix"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    array-length v7, v3

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v4, v6}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 189
    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move v8, v5

    invoke-virtual/range {v2 .. v9}, Landroid/graphics/Bitmap;->getPixels([IIIIIII)V

    .line 191
    add-int/lit8 v43, v5, -0x1

    .line 192
    .local v43, "wm":I
    add-int/lit8 v25, v9, -0x1

    .line 193
    .local v25, "hm":I
    mul-int v41, v5, v9

    .line 194
    .local v41, "wh":I
    add-int v4, p3, p3

    add-int/lit8 v15, v4, 0x1

    .line 196
    .local v15, "div":I
    move/from16 v0, v41

    new-array v0, v0, [I

    move-object/from16 v28, v0

    .line 197
    .local v28, "r":[I
    move/from16 v0, v41

    new-array v0, v0, [I

    move-object/from16 v20, v0

    .line 198
    .local v20, "g":[I
    move/from16 v0, v41

    new-array v10, v0, [I

    .line 200
    .local v10, "b":[I
    invoke-static {v5, v9}, Ljava/lang/Math;->max(II)I

    move-result v4

    new-array v0, v4, [I

    move-object/from16 v40, v0

    .line 202
    .local v40, "vmin":[I
    add-int/lit8 v4, v15, 0x1

    shr-int/lit8 v16, v4, 0x1

    .line 203
    .local v16, "divsum":I
    mul-int v16, v16, v16

    .line 204
    move/from16 v0, v16

    mul-int/lit16 v4, v0, 0x100

    new-array v0, v4, [I

    move-object/from16 v17, v0

    .line 205
    .local v17, "dv":[I
    const/16 v26, 0x0

    .local v26, "i":I
    :goto_1
    move/from16 v0, v16

    mul-int/lit16 v4, v0, 0x100

    move/from16 v0, v26

    if-ge v0, v4, :cond_1

    .line 206
    div-int v4, v26, v16

    aput v4, v17, v26

    .line 205
    add-int/lit8 v26, v26, 0x1

    goto :goto_1

    .line 209
    :cond_1
    const/16 v46, 0x0

    .local v46, "yi":I
    move/from16 v48, v46

    .line 211
    .local v48, "yw":I
    const/4 v4, 0x3

    filled-new-array {v15, v4}, [I

    move-result-object v4

    sget-object v6, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    invoke-static {v6, v4}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v35

    check-cast v35, [[I

    .line 216
    .local v35, "stack":[[I
    add-int/lit8 v29, p3, 0x1

    .line 220
    .local v29, "r1":I
    const/16 v45, 0x0

    .local v45, "y":I
    :goto_2
    move/from16 v0, v45

    if-ge v0, v9, :cond_6

    .line 221
    const/4 v13, 0x0

    .local v13, "bsum":I
    move/from16 v23, v13

    .local v23, "gsum":I
    move/from16 v33, v13

    .local v33, "rsum":I
    move v12, v13

    .local v12, "boutsum":I
    move/from16 v22, v13

    .local v22, "goutsum":I
    move/from16 v32, v13

    .local v32, "routsum":I
    move v11, v13

    .local v11, "binsum":I
    move/from16 v21, v13

    .local v21, "ginsum":I
    move/from16 v31, v13

    .line 222
    .local v31, "rinsum":I
    move/from16 v0, p3

    neg-int v0, v0

    move/from16 v26, v0

    :goto_3
    move/from16 v0, v26

    move/from16 v1, p3

    if-gt v0, v1, :cond_3

    .line 223
    const/4 v4, 0x0

    move/from16 v0, v26

    invoke-static {v0, v4}, Ljava/lang/Math;->max(II)I

    move-result v4

    move/from16 v0, v43

    invoke-static {v0, v4}, Ljava/lang/Math;->min(II)I

    move-result v4

    add-int v4, v4, v46

    aget v27, v3, v4

    .line 224
    .local v27, "p":I
    add-int v4, v26, p3

    aget-object v34, v35, v4

    .line 225
    .local v34, "sir":[I
    const/4 v4, 0x0

    const/high16 v6, 0xff0000

    and-int v6, v6, v27

    shr-int/lit8 v6, v6, 0x10

    aput v6, v34, v4

    .line 226
    const/4 v4, 0x1

    const v6, 0xff00

    and-int v6, v6, v27

    shr-int/lit8 v6, v6, 0x8

    aput v6, v34, v4

    .line 227
    const/4 v4, 0x2

    move/from16 v0, v27

    and-int/lit16 v6, v0, 0xff

    aput v6, v34, v4

    .line 228
    invoke-static/range {v26 .. v26}, Ljava/lang/Math;->abs(I)I

    move-result v4

    sub-int v30, v29, v4

    .line 229
    .local v30, "rbs":I
    const/4 v4, 0x0

    aget v4, v34, v4

    mul-int v4, v4, v30

    add-int v33, v33, v4

    .line 230
    const/4 v4, 0x1

    aget v4, v34, v4

    mul-int v4, v4, v30

    add-int v23, v23, v4

    .line 231
    const/4 v4, 0x2

    aget v4, v34, v4

    mul-int v4, v4, v30

    add-int/2addr v13, v4

    .line 232
    if-lez v26, :cond_2

    .line 233
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v31, v31, v4

    .line 234
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v21, v21, v4

    .line 235
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v11, v4

    .line 222
    :goto_4
    add-int/lit8 v26, v26, 0x1

    goto :goto_3

    .line 237
    :cond_2
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v32, v32, v4

    .line 238
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v22, v22, v4

    .line 239
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v12, v4

    goto :goto_4

    .line 242
    .end local v27    # "p":I
    .end local v30    # "rbs":I
    .end local v34    # "sir":[I
    :cond_3
    move/from16 v36, p3

    .line 244
    .local v36, "stackpointer":I
    const/16 v44, 0x0

    .local v44, "x":I
    :goto_5
    move/from16 v0, v44

    if-ge v0, v5, :cond_5

    .line 246
    aget v4, v17, v33

    aput v4, v28, v46

    .line 247
    aget v4, v17, v23

    aput v4, v20, v46

    .line 248
    aget v4, v17, v13

    aput v4, v10, v46

    .line 249
    sub-int v33, v33, v32

    .line 250
    sub-int v23, v23, v22

    .line 251
    sub-int/2addr v13, v12

    .line 253
    sub-int v4, v36, p3

    add-int v37, v4, v15

    .line 254
    .local v37, "stackstart":I
    rem-int v4, v37, v15

    aget-object v34, v35, v4

    .line 256
    .restart local v34    # "sir":[I
    const/4 v4, 0x0

    aget v4, v34, v4

    sub-int v32, v32, v4

    .line 257
    const/4 v4, 0x1

    aget v4, v34, v4

    sub-int v22, v22, v4

    .line 258
    const/4 v4, 0x2

    aget v4, v34, v4

    sub-int/2addr v12, v4

    .line 260
    if-nez v45, :cond_4

    .line 261
    add-int v4, v44, p3

    add-int/lit8 v4, v4, 0x1

    move/from16 v0, v43

    invoke-static {v4, v0}, Ljava/lang/Math;->min(II)I

    move-result v4

    aput v4, v40, v44

    .line 263
    :cond_4
    aget v4, v40, v44

    add-int v4, v4, v48

    aget v27, v3, v4

    .line 265
    .restart local v27    # "p":I
    const/4 v4, 0x0

    const/high16 v6, 0xff0000

    and-int v6, v6, v27

    shr-int/lit8 v6, v6, 0x10

    aput v6, v34, v4

    .line 266
    const/4 v4, 0x1

    const v6, 0xff00

    and-int v6, v6, v27

    shr-int/lit8 v6, v6, 0x8

    aput v6, v34, v4

    .line 267
    const/4 v4, 0x2

    move/from16 v0, v27

    and-int/lit16 v6, v0, 0xff

    aput v6, v34, v4

    .line 269
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v31, v31, v4

    .line 270
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v21, v21, v4

    .line 271
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v11, v4

    .line 273
    add-int v33, v33, v31

    .line 274
    add-int v23, v23, v21

    .line 275
    add-int/2addr v13, v11

    .line 277
    add-int/lit8 v4, v36, 0x1

    rem-int v36, v4, v15

    .line 278
    rem-int v4, v36, v15

    aget-object v34, v35, v4

    .line 280
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v32, v32, v4

    .line 281
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v22, v22, v4

    .line 282
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v12, v4

    .line 284
    const/4 v4, 0x0

    aget v4, v34, v4

    sub-int v31, v31, v4

    .line 285
    const/4 v4, 0x1

    aget v4, v34, v4

    sub-int v21, v21, v4

    .line 286
    const/4 v4, 0x2

    aget v4, v34, v4

    sub-int/2addr v11, v4

    .line 288
    add-int/lit8 v46, v46, 0x1

    .line 244
    add-int/lit8 v44, v44, 0x1

    goto/16 :goto_5

    .line 290
    .end local v27    # "p":I
    .end local v34    # "sir":[I
    .end local v37    # "stackstart":I
    :cond_5
    add-int v48, v48, v5

    .line 220
    add-int/lit8 v45, v45, 0x1

    goto/16 :goto_2

    .line 292
    .end local v11    # "binsum":I
    .end local v12    # "boutsum":I
    .end local v13    # "bsum":I
    .end local v21    # "ginsum":I
    .end local v22    # "goutsum":I
    .end local v23    # "gsum":I
    .end local v31    # "rinsum":I
    .end local v32    # "routsum":I
    .end local v33    # "rsum":I
    .end local v36    # "stackpointer":I
    .end local v44    # "x":I
    :cond_6
    const/16 v44, 0x0

    .restart local v44    # "x":I
    :goto_6
    move/from16 v0, v44

    if-ge v0, v5, :cond_c

    .line 293
    const/4 v13, 0x0

    .restart local v13    # "bsum":I
    move/from16 v23, v13

    .restart local v23    # "gsum":I
    move/from16 v33, v13

    .restart local v33    # "rsum":I
    move v12, v13

    .restart local v12    # "boutsum":I
    move/from16 v22, v13

    .restart local v22    # "goutsum":I
    move/from16 v32, v13

    .restart local v32    # "routsum":I
    move v11, v13

    .restart local v11    # "binsum":I
    move/from16 v21, v13

    .restart local v21    # "ginsum":I
    move/from16 v31, v13

    .line 294
    .restart local v31    # "rinsum":I
    move/from16 v0, p3

    neg-int v4, v0

    mul-int v47, v4, v5

    .line 295
    .local v47, "yp":I
    move/from16 v0, p3

    neg-int v0, v0

    move/from16 v26, v0

    :goto_7
    move/from16 v0, v26

    move/from16 v1, p3

    if-gt v0, v1, :cond_9

    .line 296
    const/4 v4, 0x0

    move/from16 v0, v47

    invoke-static {v4, v0}, Ljava/lang/Math;->max(II)I

    move-result v4

    add-int v46, v4, v44

    .line 298
    add-int v4, v26, p3

    aget-object v34, v35, v4

    .line 300
    .restart local v34    # "sir":[I
    const/4 v4, 0x0

    aget v6, v28, v46

    aput v6, v34, v4

    .line 301
    const/4 v4, 0x1

    aget v6, v20, v46

    aput v6, v34, v4

    .line 302
    const/4 v4, 0x2

    aget v6, v10, v46

    aput v6, v34, v4

    .line 304
    invoke-static/range {v26 .. v26}, Ljava/lang/Math;->abs(I)I

    move-result v4

    sub-int v30, v29, v4

    .line 306
    .restart local v30    # "rbs":I
    aget v4, v28, v46

    mul-int v4, v4, v30

    add-int v33, v33, v4

    .line 307
    aget v4, v20, v46

    mul-int v4, v4, v30

    add-int v23, v23, v4

    .line 308
    aget v4, v10, v46

    mul-int v4, v4, v30

    add-int/2addr v13, v4

    .line 310
    if-lez v26, :cond_8

    .line 311
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v31, v31, v4

    .line 312
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v21, v21, v4

    .line 313
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v11, v4

    .line 320
    :goto_8
    move/from16 v0, v26

    move/from16 v1, v25

    if-ge v0, v1, :cond_7

    .line 321
    add-int v47, v47, v5

    .line 295
    :cond_7
    add-int/lit8 v26, v26, 0x1

    goto :goto_7

    .line 315
    :cond_8
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v32, v32, v4

    .line 316
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v22, v22, v4

    .line 317
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v12, v4

    goto :goto_8

    .line 324
    .end local v30    # "rbs":I
    .end local v34    # "sir":[I
    :cond_9
    move/from16 v46, v44

    .line 325
    move/from16 v36, p3

    .line 326
    .restart local v36    # "stackpointer":I
    const/16 v45, 0x0

    :goto_9
    move/from16 v0, v45

    if-ge v0, v9, :cond_b

    .line 328
    const/high16 v4, -0x1000000

    aget v6, v3, v46

    and-int/2addr v4, v6

    aget v6, v17, v33

    shl-int/lit8 v6, v6, 0x10

    or-int/2addr v4, v6

    aget v6, v17, v23

    shl-int/lit8 v6, v6, 0x8

    or-int/2addr v4, v6

    aget v6, v17, v13

    or-int/2addr v4, v6

    aput v4, v3, v46

    .line 330
    sub-int v33, v33, v32

    .line 331
    sub-int v23, v23, v22

    .line 332
    sub-int/2addr v13, v12

    .line 334
    sub-int v4, v36, p3

    add-int v37, v4, v15

    .line 335
    .restart local v37    # "stackstart":I
    rem-int v4, v37, v15

    aget-object v34, v35, v4

    .line 337
    .restart local v34    # "sir":[I
    const/4 v4, 0x0

    aget v4, v34, v4

    sub-int v32, v32, v4

    .line 338
    const/4 v4, 0x1

    aget v4, v34, v4

    sub-int v22, v22, v4

    .line 339
    const/4 v4, 0x2

    aget v4, v34, v4

    sub-int/2addr v12, v4

    .line 341
    if-nez v44, :cond_a

    .line 342
    add-int v4, v45, v29

    move/from16 v0, v25

    invoke-static {v4, v0}, Ljava/lang/Math;->min(II)I

    move-result v4

    mul-int/2addr v4, v5

    aput v4, v40, v45

    .line 344
    :cond_a
    aget v4, v40, v45

    add-int v27, v44, v4

    .line 346
    .restart local v27    # "p":I
    const/4 v4, 0x0

    aget v6, v28, v27

    aput v6, v34, v4

    .line 347
    const/4 v4, 0x1

    aget v6, v20, v27

    aput v6, v34, v4

    .line 348
    const/4 v4, 0x2

    aget v6, v10, v27

    aput v6, v34, v4

    .line 350
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v31, v31, v4

    .line 351
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v21, v21, v4

    .line 352
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v11, v4

    .line 354
    add-int v33, v33, v31

    .line 355
    add-int v23, v23, v21

    .line 356
    add-int/2addr v13, v11

    .line 358
    add-int/lit8 v4, v36, 0x1

    rem-int v36, v4, v15

    .line 359
    aget-object v34, v35, v36

    .line 361
    const/4 v4, 0x0

    aget v4, v34, v4

    add-int v32, v32, v4

    .line 362
    const/4 v4, 0x1

    aget v4, v34, v4

    add-int v22, v22, v4

    .line 363
    const/4 v4, 0x2

    aget v4, v34, v4

    add-int/2addr v12, v4

    .line 365
    const/4 v4, 0x0

    aget v4, v34, v4

    sub-int v31, v31, v4

    .line 366
    const/4 v4, 0x1

    aget v4, v34, v4

    sub-int v21, v21, v4

    .line 367
    const/4 v4, 0x2

    aget v4, v34, v4

    sub-int/2addr v11, v4

    .line 369
    add-int v46, v46, v5

    .line 326
    add-int/lit8 v45, v45, 0x1

    goto/16 :goto_9

    .line 292
    .end local v27    # "p":I
    .end local v34    # "sir":[I
    .end local v37    # "stackstart":I
    :cond_b
    add-int/lit8 v44, v44, 0x1

    goto/16 :goto_6

    .line 373
    .end local v11    # "binsum":I
    .end local v12    # "boutsum":I
    .end local v13    # "bsum":I
    .end local v21    # "ginsum":I
    .end local v22    # "goutsum":I
    .end local v23    # "gsum":I
    .end local v31    # "rinsum":I
    .end local v32    # "routsum":I
    .end local v33    # "rsum":I
    .end local v36    # "stackpointer":I
    .end local v47    # "yp":I
    :cond_c
    const-string v4, "pix"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    array-length v7, v3

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v4, v6}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 374
    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move v8, v5

    invoke-virtual/range {v2 .. v9}, Landroid/graphics/Bitmap;->setPixels([IIIIIII)V

    .line 376
    new-instance v14, Landroid/graphics/Canvas;

    invoke-direct {v14, v2}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    .line 377
    .local v14, "canvas":Landroid/graphics/Canvas;
    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move/from16 v0, p5

    invoke-virtual {v14, v0, v4, v6, v7}, Landroid/graphics/Canvas;->drawARGB(IIII)V

    .line 378
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v18

    .line 380
    .local v18, "end":J
    const-string v4, "BlurImageView"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "jFastblur take "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    sub-long v7, v18, v38

    invoke-static {v7, v8}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " millis sec."

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v4, v6}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto/16 :goto_0
.end method

.method public renderScriptBlur(Landroid/graphics/Bitmap;IFI)Landroid/graphics/Bitmap;
    .locals 23
    .param p1, "bm"    # Landroid/graphics/Bitmap;
    .param p2, "radius"    # I
    .param p3, "divide"    # F
    .param p4, "alpha"    # I

    .prologue
    .line 70
    new-instance v15, Landroid/graphics/Rect;

    invoke-direct {v15}, Landroid/graphics/Rect;-><init>()V

    .line 71
    .local v15, "src":Landroid/graphics/Rect;
    new-instance v5, Landroid/graphics/Rect;

    invoke-direct {v5}, Landroid/graphics/Rect;-><init>()V

    .line 73
    .local v5, "dst":Landroid/graphics/Rect;
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v16

    .line 75
    .local v16, "start":J
    invoke-virtual/range {p1 .. p1}, Landroid/graphics/Bitmap;->getConfig()Landroid/graphics/Bitmap$Config;

    move-result-object v19

    const/16 v20, 0x1

    move-object/from16 v0, p1

    move-object/from16 v1, v19

    move/from16 v2, v20

    invoke-virtual {v0, v1, v2}, Landroid/graphics/Bitmap;->copy(Landroid/graphics/Bitmap$Config;Z)Landroid/graphics/Bitmap;

    move-result-object v9

    .line 77
    .local v9, "orgBitmap":Landroid/graphics/Bitmap;
    const/16 v19, 0x60

    invoke-virtual {v9}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v20

    invoke-virtual {v9}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v21

    div-int/lit8 v21, v21, 0x60

    div-int v20, v20, v21

    const/16 v21, 0x1

    move/from16 v0, v19

    move/from16 v1, v20

    move/from16 v2, v21

    invoke-static {v9, v0, v1, v2}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object v14

    .line 78
    .local v14, "smallBitmap":Landroid/graphics/Bitmap;
    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v19

    mul-int/lit8 v20, p2, 0x2

    add-int v19, v19, v20

    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v20

    mul-int/lit8 v21, p2, 0x2

    add-int v20, v20, v21

    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getConfig()Landroid/graphics/Bitmap$Config;

    move-result-object v21

    invoke-static/range {v19 .. v21}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v18

    .line 84
    .local v18, "tmpBitmap":Landroid/graphics/Bitmap;
    const/16 v19, 0x0

    move/from16 v0, v19

    iput v0, v15, Landroid/graphics/Rect;->top:I

    .line 85
    const/16 v19, 0x0

    move/from16 v0, v19

    iput v0, v15, Landroid/graphics/Rect;->left:I

    .line 86
    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v19

    move/from16 v0, v19

    iput v0, v15, Landroid/graphics/Rect;->right:I

    .line 87
    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v19

    move/from16 v0, v19

    iput v0, v15, Landroid/graphics/Rect;->bottom:I

    .line 88
    move/from16 v0, p2

    iput v0, v5, Landroid/graphics/Rect;->top:I

    .line 89
    move/from16 v0, p2

    iput v0, v5, Landroid/graphics/Rect;->left:I

    .line 90
    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v19

    move/from16 v0, v19

    iput v0, v5, Landroid/graphics/Rect;->right:I

    .line 91
    invoke-virtual {v14}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v19

    move/from16 v0, v19

    iput v0, v5, Landroid/graphics/Rect;->bottom:I

    .line 93
    new-instance v4, Landroid/graphics/Canvas;

    move-object/from16 v0, v18

    invoke-direct {v4, v0}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    .line 94
    .local v4, "canvas":Landroid/graphics/Canvas;
    new-instance v11, Landroid/graphics/Paint;

    invoke-direct {v11}, Landroid/graphics/Paint;-><init>()V

    .line 95
    .local v11, "paint":Landroid/graphics/Paint;
    sget-object v19, Landroid/graphics/Paint$Style;->FILL_AND_STROKE:Landroid/graphics/Paint$Style;

    move-object/from16 v0, v19

    invoke-virtual {v11, v0}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 96
    const/16 v19, 0x1

    move/from16 v0, v19

    invoke-virtual {v11, v0}, Landroid/graphics/Paint;->setAntiAlias(Z)V

    .line 97
    const/16 v19, 0xff

    const/16 v20, 0xff

    const/16 v21, 0xff

    const/16 v22, 0xff

    move/from16 v0, v19

    move/from16 v1, v20

    move/from16 v2, v21

    move/from16 v3, v22

    invoke-virtual {v4, v0, v1, v2, v3}, Landroid/graphics/Canvas;->drawARGB(IIII)V

    .line 98
    invoke-virtual {v4, v14, v15, v5, v11}, Landroid/graphics/Canvas;->drawBitmap(Landroid/graphics/Bitmap;Landroid/graphics/Rect;Landroid/graphics/Rect;Landroid/graphics/Paint;)V

    .line 101
    invoke-virtual/range {p0 .. p0}, Lcom/alensw/PicFolder/BlurImageView;->getContext()Landroid/content/Context;

    move-result-object v19

    invoke-static/range {v19 .. v19}, Landroid/renderscript/RenderScript;->create(Landroid/content/Context;)Landroid/renderscript/RenderScript;

    move-result-object v12

    .line 102
    .local v12, "rs":Landroid/renderscript/RenderScript;
    move-object/from16 v0, v18

    invoke-static {v12, v0}, Landroid/renderscript/Allocation;->createFromBitmap(Landroid/renderscript/RenderScript;Landroid/graphics/Bitmap;)Landroid/renderscript/Allocation;

    move-result-object v8

    .line 103
    .local v8, "input":Landroid/renderscript/Allocation;
    move-object/from16 v0, v18

    invoke-static {v12, v0}, Landroid/renderscript/Allocation;->createFromBitmap(Landroid/renderscript/RenderScript;Landroid/graphics/Bitmap;)Landroid/renderscript/Allocation;

    move-result-object v10

    .line 104
    .local v10, "output":Landroid/renderscript/Allocation;
    invoke-static {v12}, Landroid/renderscript/Element;->U8_4(Landroid/renderscript/RenderScript;)Landroid/renderscript/Element;

    move-result-object v19

    move-object/from16 v0, v19

    invoke-static {v12, v0}, Landroid/renderscript/ScriptIntrinsicBlur;->create(Landroid/renderscript/RenderScript;Landroid/renderscript/Element;)Landroid/renderscript/ScriptIntrinsicBlur;

    move-result-object v13

    .line 105
    .local v13, "script":Landroid/renderscript/ScriptIntrinsicBlur;
    move/from16 v0, p2

    int-to-float v0, v0

    move/from16 v19, v0

    move/from16 v0, v19

    invoke-virtual {v13, v0}, Landroid/renderscript/ScriptIntrinsicBlur;->setRadius(F)V

    .line 106
    invoke-virtual {v13, v8}, Landroid/renderscript/ScriptIntrinsicBlur;->setInput(Landroid/renderscript/Allocation;)V

    .line 107
    invoke-virtual {v13, v10}, Landroid/renderscript/ScriptIntrinsicBlur;->forEach(Landroid/renderscript/Allocation;)V

    .line 108
    move-object/from16 v0, v18

    invoke-virtual {v10, v0}, Landroid/renderscript/Allocation;->copyTo(Landroid/graphics/Bitmap;)V

    .line 109
    invoke-virtual {v12}, Landroid/renderscript/RenderScript;->destroy()V

    .line 112
    invoke-virtual {v4, v14}, Landroid/graphics/Canvas;->setBitmap(Landroid/graphics/Bitmap;)V

    .line 113
    move-object/from16 v0, v18

    invoke-virtual {v4, v0, v5, v15, v11}, Landroid/graphics/Canvas;->drawBitmap(Landroid/graphics/Bitmap;Landroid/graphics/Rect;Landroid/graphics/Rect;Landroid/graphics/Paint;)V

    .line 114
    const/16 v19, 0x0

    const/16 v20, 0x0

    const/16 v21, 0x0

    move/from16 v0, p4

    move/from16 v1, v19

    move/from16 v2, v20

    move/from16 v3, v21

    invoke-virtual {v4, v0, v1, v2, v3}, Landroid/graphics/Canvas;->drawARGB(IIII)V

    .line 116
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v6

    .line 118
    .local v6, "end":J
    const-string v19, "BlurImageView"

    new-instance v20, Ljava/lang/StringBuilder;

    invoke-direct/range {v20 .. v20}, Ljava/lang/StringBuilder;-><init>()V

    const-string v21, "setBlurImageBitmap take "

    invoke-virtual/range {v20 .. v21}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v20

    sub-long v21, v6, v16

    invoke-static/range {v21 .. v22}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v21

    invoke-virtual/range {v20 .. v21}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v20

    const-string v21, " millis sec."

    invoke-virtual/range {v20 .. v21}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v20

    invoke-virtual/range {v20 .. v20}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v20

    invoke-static/range {v19 .. v20}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 119
    return-object v14
.end method

.method public setAlpha(I)V
    .locals 0
    .param p1, "alpha"    # I

    .prologue
    .line 46
    sput p1, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    .line 47
    return-void
.end method

.method public setBlurImageBitmap(Landroid/graphics/Bitmap;)V
    .locals 3
    .param p1, "bm"    # Landroid/graphics/Bitmap;

    .prologue
    .line 57
    sget v0, Lcom/alensw/PicFolder/BlurImageView;->RADIUS:I

    sget v1, Lcom/alensw/PicFolder/BlurImageView;->DIVIDE:F

    sget v2, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    invoke-virtual {p0, p1, v0, v1, v2}, Lcom/alensw/PicFolder/BlurImageView;->setBlurImageBitmap(Landroid/graphics/Bitmap;IFI)V

    .line 58
    return-void
.end method

.method public setBlurImageBitmap(Landroid/graphics/Bitmap;IFI)V
    .locals 6
    .param p1, "bm"    # Landroid/graphics/Bitmap;
    .param p2, "radius"    # I
    .param p3, "divide"    # F
    .param p4, "alpha"    # I

    .prologue
    .line 123
    iget-object v1, p0, Lcom/alensw/PicFolder/BlurImageView;->mContext:Landroid/content/Context;

    move-object v0, p0

    move-object v2, p1

    move v3, p2

    move v4, p3

    move v5, p4

    invoke-virtual/range {v0 .. v5}, Lcom/alensw/PicFolder/BlurImageView;->jFastblur(Landroid/content/Context;Landroid/graphics/Bitmap;IFI)Landroid/graphics/Bitmap;

    move-result-object v0

    invoke-virtual {p0, v0}, Lcom/alensw/PicFolder/BlurImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V

    .line 124
    return-void
.end method

.method public setBlurImageDrawable(Landroid/graphics/drawable/Drawable;)V
    .locals 4
    .param p1, "drawable"    # Landroid/graphics/drawable/Drawable;

    .prologue
    .line 127
    check-cast p1, Landroid/graphics/drawable/BitmapDrawable;

    .end local p1    # "drawable":Landroid/graphics/drawable/Drawable;
    invoke-virtual {p1}, Landroid/graphics/drawable/BitmapDrawable;->getBitmap()Landroid/graphics/Bitmap;

    move-result-object v0

    sget v1, Lcom/alensw/PicFolder/BlurImageView;->RADIUS:I

    sget v2, Lcom/alensw/PicFolder/BlurImageView;->DIVIDE:F

    sget v3, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    invoke-virtual {p0, v0, v1, v2, v3}, Lcom/alensw/PicFolder/BlurImageView;->setBlurImageBitmap(Landroid/graphics/Bitmap;IFI)V

    .line 128
    return-void
.end method

.method public setBlurImageDrawable(Landroid/graphics/drawable/Drawable;IFI)V
    .locals 2
    .param p1, "drawable"    # Landroid/graphics/drawable/Drawable;
    .param p2, "radius"    # I
    .param p3, "divide"    # F
    .param p4, "alpha"    # I

    .prologue
    .line 132
    const-string v0, "BlurImageView"

    const-string v1, "setBlurImageDrawable"

    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 133
    check-cast p1, Landroid/graphics/drawable/BitmapDrawable;

    .end local p1    # "drawable":Landroid/graphics/drawable/Drawable;
    invoke-virtual {p1}, Landroid/graphics/drawable/BitmapDrawable;->getBitmap()Landroid/graphics/Bitmap;

    move-result-object v0

    invoke-virtual {p0, v0, p2, p3, p4}, Lcom/alensw/PicFolder/BlurImageView;->setBlurImageBitmap(Landroid/graphics/Bitmap;IFI)V

    .line 134
    return-void
.end method

.method public setWallpaperAsImage()V
    .locals 4

    .prologue
    .line 52
    const-string v0, "BlurImageView"

    const-string v1, "setWallpaperAsImage"

    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 53
    sget-object v0, Lcom/alensw/PicFolder/BlurImageView;->wallpaperManager:Landroid/app/WallpaperManager;

    invoke-virtual {v0}, Landroid/app/WallpaperManager;->getDrawable()Landroid/graphics/drawable/Drawable;

    move-result-object v0

    sget v1, Lcom/alensw/PicFolder/BlurImageView;->RADIUS:I

    sget v2, Lcom/alensw/PicFolder/BlurImageView;->DIVIDE:F

    sget v3, Lcom/alensw/PicFolder/BlurImageView;->ALPHA:I

    invoke-virtual {p0, v0, v1, v2, v3}, Lcom/alensw/PicFolder/BlurImageView;->setBlurImageDrawable(Landroid/graphics/drawable/Drawable;IFI)V

    .line 54
    return-void
.end method
