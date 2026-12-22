log_info("akhenaten: localization config started")

game_languages = [
  {
    lang:"en", caption:"English", key:"english",
    base_table:"localization_base_en", table:"localization_en", message_table:"eventmsg_en", game_messages:"game_messages_en"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    is_bitmap_font:true
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"ru", caption:"Russian", key:"russian",
    base_table:"localization_base_ru", table:"localization_ru", message_table:"eventmsg_ru", game_messages:"game_messages_ru"
    symbols:"А,Б,В,Г,Д,Е,Ж,З,И,Й,К,Л,М,Н,О,П,Р,С,Т,У,Ф,Х,Ц,Ч,Ш,Щ,Ъ,Ы,Ь,Э,Ю,Я,а,б,в,г,д,е,ж,з,и,й,к,л,м,н,о,п,р,с,т,у,ф,х,ц,ч,ш,щ,ъ,ы,ь,э,ю,я"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"ru_f", caption:"Russian (Fargus)", key:"russian_fargus",
    base_table:"localization_base_ru_f", table:"localization_ru_f", message_table:"eventmsg_ru_f", game_messages:"game_messages_ru_f"
    symbols:"А,Б,В,Г,Д,Е,Ж,З,И,Й,К,Л,М,Н,О,П,Р,С,Т,У,Ф,Х,Ц,Ч,Ш,Щ,Ъ,Ы,Ь,Э,Ю,Я,а,б,в,г,д,е,ж,з,и,й,к,л,м,н,о,п,р,с,т,у,ф,х,ц,ч,ш,щ,ъ,ы,ь,э,ю,я"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"de", caption:"German", key:"german",
    base_table:"localization_base_de", table:"localization_de", message_table:"eventmsg_de", game_messages:"game_messages_de"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z,Ä,ä,Ö,ö,Ü,ü,É,é,À,à,È,è,ù"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"fr", caption:"French", key:"french",
    base_table:"localization_base_fr", table:"localization_fr", message_table:"eventmsg_fr", game_messages:"game_messages_fr"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z,À,Â,Ç,É,È,Ê,Ë,Î,Ï,Ô,Œ,Ù,Û,Ü,à,â,ç,é,è,ê,ë,î,ï,ô,œ,ù,û,ü,«,»"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"it", caption:"Italian", key:"italian",
    base_table:"localization_base_it", table:"localization_it", message_table:"eventmsg_it", game_messages:"game_messages_it"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z,À,È,É,Ì,Ò,Ù,à,è,é,ì,ò,ù"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"kr", caption:"Korean", key:"korean",
    base_table:"localization_base_kr", table:"localization_kr", message_table:"eventmsg_kr", game_messages:"game_messages_kr"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"po", caption:"Polish", key:"polish",
    base_table:"localization_base_po", table:"localization_po", message_table:"eventmsg_po", game_messages:"game_messages_po"
    symbols:"A,Ą,B,C,Ć,D,E,Ę,F,G,H,I,J,K,L,Ł,M,N,Ń,O,Ó,P,Q,R,S,Ś,T,U,V,W,X,Y,Z,Ź,Ż,a,ą,b,c,ć,d,e,ę,f,g,h,i,j,k,l,ł,m,n,ń,o,ó,p,q,r,s,ś,t,u,v,w,x,y,z,ź,ż,„,”,’,‘,–,—,…"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"pr", caption:"Portugese", key:"portugese",
    base_table:"localization_base_pr", table:"localization_pr", message_table:"eventmsg_pr", game_messages:"game_messages_pr"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"sp", caption:"Spanish", key:"spanish",
    base_table:"localization_base_sp", table:"localization_sp", message_table:"eventmsg_sp", game_messages:"game_messages_sp"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    is_bitmap_font:true
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:2, ttf_letter_spacing_delta:-1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:2, ttf_letter_spacing_delta:-1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:2, ttf_letter_spacing_delta:-1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:3, ttf_letter_spacing_delta:-1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:2, ttf_letter_spacing_delta:-2, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:2, ttf_letter_spacing_delta:-2, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:2, ttf_letter_spacing_delta:-1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:18, letter_spacing:1, ttf_line_height_delta:-4, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"ci", caption:"Chinese (Simple)", key:"chinese_s",
    base_table:"localization_base_ci", table:"localization_ci", message_table:"eventmsg_ci", game_messages:"game_messages_ci"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"ch", caption:"Chinese (Tradition)", key:"chinese_c",
    base_table:"localization_base_ch", table:"localization_ch", message_table:"eventmsg_ch", game_messages:"game_messages_ch"
    symbols:"A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, ttf_letter_spacing_delta:-1, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:1, ttf_letter_spacing_delta:1, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:-1, ttf_letter_spacing_delta:2, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:0, ttf_letter_spacing_delta:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }

  {
    lang:"hu", caption:"Magyar", key:"hungarian",
    base_table:"localization_base_hu", table:"localization_hu", message_table:"eventmsg_hu", game_messages:"game_messages_hu"
    symbols:"A,Á,B,C,D,E,É,F,G,H,I,Í,J,K,L,M,N,O,Ó,Ö,Ő,P,Q,R,S,T,U,Ú,Ü,Ű,V,W,X,Y,Z,a,á,b,c,d,e,é,f,g,h,i,í,j,k,l,m,n,o,ó,ö,ő,p,q,r,s,t,u,ú,ü,ű,v,w,x,y,z"
    font:"data/neucha.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:13, color:0xffffffff, bold:false, line_height:12, letter_spacing:0, embolden_x:34, embolden_y:4, scale_x:1.12, alpha_threshold:100, y_offset:-3 },
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:1, embolden_x:-28, embolden_y:-14, scale_x:1.16, bevel_color:0xfff7deb5, bevel_strength:2.2, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_NORMAL_WHITE_ON_DARK, size:17, color:0xfff7deb5, bold:false, line_height:14, letter_spacing:1, embolden_x:10, embolden_y:5, scale_x:1.03, scale_y:0.95, supersample:4, skew_x:0.09, y_offset:0 },
      { type: FONT_NORMAL_YELLOW, size:15, color:0xffffc208, bold:false, line_height:14, letter_spacing:1, embolden_x:18, embolden_y:9, scale_x:1.21, bevel_color:0xffffd408, bevel_strength:2.2, bevel_inner:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, bevel_shade_color:0xffff8408, bevel_shade_strength:2.6, supersample:4, skew_x:0.09, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2100, y_offset:-1 },
      { type: FONT_NORMAL_BLUE, size:17, color:0xff00efde, bold:false, line_height:14, letter_spacing:2, embolden_x:12, embolden_y:6, scale_x:1.075, shadow_passes:1, shadow_dx:-1, shadow_dy:-1, shadow_color:0xff4a2910, y_offset:0 },
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:28, color:0xff422908, bold:false, line_height:18, letter_spacing:0, embolden_x:-24, embolden_y:-10, scale_x:1.22, bevel_color:0xffffcea5, bevel_strength:1.8, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.12, glyph_pad:1, y_offset:3 },
      { type: FONT_LARGE_BLACK_ON_DARK, size:26, color:0xff291000, bold:false, line_height:18, letter_spacing:0, embolden_x:14, embolden_y:7, scale_x:1.235, scale_y:0.95, skew_x:0.10, supersample:4, bevel_color:0xffdeb594, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, glyph_pad:1, y_offset:7 },
      { type: FONT_SMALL_OUTLINED, size:11, color:0xffffffff, bold:false, line_height:12, letter_spacing:1, embolden_x:40, embolden_y:26, outline:1, outline_color:0xff000000, scale_x:1.58, scale_y:0.98, alpha_threshold:128, y_offset:-2 },
      { type: FONT_NORMAL_BLACK_ON_DARK, size:15, color:0xff210000, bold:false, line_height:14, letter_spacing:1, embolden_x:-8, embolden_y:-4, scale_x:1.21, bevel_color:0xffdeb594, bevel_strength:2.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.09, glyph_pad:1, y_offset:-1 },
      { type: FONT_SMALL_SHADED, size:14, color:0xffffffff, bold:false, line_height:12, letter_spacing:2, embolden_x:54, embolden_y:27, scale_x:0.96, scale_y:0.95, alpha_threshold:128, y_offset:-2 },
      { type: FONT_MENU_BLACK_ON_LIGHT, size:16, color:0xff390800, bold:false, line_height:14, letter_spacing:1, embolden_x:18, embolden_y:12, scale_x:1.06, bevel_color:0xfff7deb5, bevel_strength:3.0, bevel_outside:1, bevel_light_x:0.78, bevel_light_y:0.50, bevel_reach:2, supersample:4, skew_x:0.08, glyph_pad:1, y_offset:-1 }
    ]
  }
  // >>> zh-language-pack (generated by tools/build_pack.py - do not edit by hand)
  {
    lang:"zh", caption:"中文 (简体)", key:"chinese_simplified",
    base_table:"localization_base_zh", table:"localization_zh", message_table:"eventmsg_zh", game_messages:"game_messages_zh"
    symbols:"!,#,$,%,&,',(,),*,+,-,.,/,0,1,2,3,4,5,6,7,8,9,:,;,<,=,>,?,@,A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,[,],^,_,`,a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z,{,|,},~,—,“,”,…,€,、,。,《,》,「,」,一,丁,七,万,丈,三,上,下,不,与,丑,专,且,世,丘,业,丛,东,丝,丢,两,严,丧,个,中,丰,串,临,丹,为,主,丽,举,乃,久,么,义,之,乌,乎,乏,乐,乔,乘,九,也,习,乡,书,买,乱,乳,了,予,争,事,二,于,亏,云,互,五,井,亚,些,亟,亡,亢,交,亦,产,亨,享,亭,亮,亲,亵,人,什,仁,仅,仆,仇,今,介,仍,从,仓,仔,他,仗,付,代,令,以,仪,们,仰,件,价,任,份,仿,企,伊,伍,伏,伐,休,众,优,伙,会,伟,传,伤,伦,伯,估,伴,伸,似,但,位,低,住,佐,佑,体,何,余,佛,作,你,佣,佩,佳,使,侈,例,侍,侏,供,依,侣,侧,侨,侵,便,促,俄,俑,俗,俘,保,信,俭,修,俯,俱,俸,倍,倒,倘,候,借,倦,债,值,倾,假,偏,做,停,健,偶,偷,偿,储,催,傲,像,僚,僧,僵,僻,儒,儿,允,元,兄,充,兆,先,光,克,免,兑,入,全,八,公,六,兰,共,关,兴,兵,其,具,典,养,兼,兽,内,册,再,冒,写,军,农,冠,冤,冥,冬,冰,冲,决,况,冶,冷,冻,净,准,凉,减,凑,几,凡,凭,凯,凳,凶,凸,出,击,函,凿,刀,分,切,划,列,则,刚,创,初,删,判,刨,利,别,到,制,刷,刺,刻,剁,剂,剃,削,前,剑,剔,剥,剧,剩,副,割,剿,劈,力,劝,办,功,加,务,劣,动,助,努,劫,励,劲,劳,势,勃,勇,勉,勒,勘,募,勤,勾,勿,匀,包,匕,化,北,匠,匪,匮,匹,区,医,十,千,升,午,半,华,协,卑,卓,单,卖,南,博,卜,占,卡,卢,卧,卫,印,危,即,却,卷,卸,厂,厄,厅,历,厉,压,厌,厚,原,厨,去,参,又,叉,及,友,双,反,发,取,受,变,叙,叛,叠,口,古,句,另,只,叫,召,叮,可,台,史,右,叶,号,司,叹,吃,各,合,吉,同,名,后,吏,向,吓,吗,君,吞,否,吧,吨,含,听,启,吱,吵,吸,吹,吼,呀,呃,呆,呈,告,呐,员,呛,呢,周,呱,味,呼,命,咄,和,咎,咒,咕,咨,咬,咳,咴,哀,品,哇,哈,响,哦,哨,哪,哭,哲,唉,唤,唬,售,唯,唱,商,啊,啤,喂,善,喊,喔,喘,喜,喝,喧,喷,嗣,嗽,嘈,嘉,嘛,嘱,嘲,嘴,噜,噢,噤,器,噪,噬,嚼,囊,囚,四,回,因,团,囤,园,困,围,固,国,图,圆,圈,土,圣,在,地,场,址,均,坊,坍,坎,坏,坐,坑,块,坚,坛,坝,坟,坡,坦,坯,垂,型,垒,垫,垮,埃,埋,城,域,培,基,堂,堆,堡,堤,堪,堵,塌,塑,塔,塘,塞,填,境,墅,墓,墙,增,墟,墨,壁,壤,士,壮,声,壳,壶,处,备,复,夏,外,多,夜,够,大,天,太,夫,央,夯,失,头,夷,夸,夹,夺,奇,奈,奉,奋,奏,奔,奖,套,奠,奢,奥,女,奴,她,好,如,妄,妆,妇,妒,妙,妥,妨,妹,妻,姆,姊,始,姐,姓,委,姻,威,娄,娅,娱,娴,娶,婚,婪,嫁,嫉,嫩,子,孔,孕,字,存,孜,孟,季,学,孩,孺,宁,它,宅,宇,守,安,完,宏,宗,官,宙,定,宜,宝,实,宠,审,客,宣,室,宥,宫,宰,害,宴,家,容,宽,宾,宿,寄,密,富,寐,寓,察,寡,寥,寸,对,寻,导,寿,封,射,将,尊,小,少,尔,尖,尘,尚,尝,尤,就,尸,尺,尼,尽,尾,局,层,居,屈,屋,屏,屑,展,属,屠,屡,履,山,岁,岂,岌,岗,岛,岩,岸,峭,峰,崇,崖,崛,崩,崭,嵌,州,巡,工,左,巧,巨,巩,差,己,已,巴,巷,币,市,布,帅,帆,师,希,帐,帕,帖,帜,帝,带,帧,席,帮,常,幅,幕,干,平,年,并,幸,幻,幼,幽,广,庄,庆,庇,床,序,库,应,底,店,庙,府,庞,废,度,座,庭,庶,康,庸,廊,廓,延,廷,建,开,异,弃,弄,弈,弊,弋,式,弓,引,弗,弟,张,弥,弩,弯,弱,弹,强,归,当,录,形,彩,彭,彰,影,役,彻,彼,往,征,径,待,很,律,徒,得,徙,御,循,微,德,心,必,忆,忍,志,忘,忙,忠,忡,忧,快,念,忽,怀,态,怅,怎,怒,怕,怖,怜,思,怠,急,性,怨,怪,总,恐,恒,恕,恢,恨,恩,恭,息,恰,恳,恶,恸,恼,悄,悉,悍,悔,悠,患,悦,您,悬,悯,悲,悼,情,惊,惑,惕,惜,惠,惧,惨,惩,惫,惯,想,惹,愁,愈,愉,意,愚,感,愤,愧,愿,慈,慌,慎,慑,慕,慢,慧,慨,慰,慷,憎,憾,懂,懈,懒,戈,戏,成,我,戒,或,战,戚,截,戮,戴,户,房,所,扁,扇,扉,手,才,扎,扑,打,扔,托,扛,扣,执,扩,扫,扬,扭,扮,扰,批,找,承,技,抄,把,抓,投,抖,抗,折,抚,抛,抢,护,报,披,抬,抱,抵,抹,抽,拂,担,拆,拉,拍,拐,拒,拔,拖,拘,拙,招,拜,拟,拢,拥,拦,拨,择,括,拯,拱,拳,拼,拽,拾,拿,持,挂,指,按,挑,挖,挚,挠,挡,挣,挤,挥,挨,挪,挫,振,挺,挽,捆,捉,捍,捏,捐,捕,捞,损,换,捧,据,捶,捷,捻,掀,授,掉,掌,排,掘,掠,探,接,控,推,掩,措,掷,揉,描,提,插,握,揣,揭,援,揽,搁,搜,搬,搭,携,摄,摆,摇,摊,摔,摘,摧,摩,摸,撑,撒,撕,撞,撤,撩,播,擅,操,擦,攒,攫,支,收,改,攻,放,政,故,效,敌,敏,救,教,敛,敞,敢,散,敦,敬,数,敲,整,文,斑,斗,料,斜,斥,斧,断,斯,新,方,施,旁,旅,旋,族,旗,无,既,日,旦,旧,早,旬,旱,时,旺,昂,昌,明,易,昔,星,映,是,昼,显,晃,晒,晓,晕,晚,晤,晨,普,景,晰,智,晾,暂,暇,暖,暗,暴,曙,曲,更,曾,替,最,月,有,朋,服,望,朝,期,木,未,末,本,术,朴,机,朽,杀,杂,权,杆,材,村,杖,杜,束,条,来,杯,杰,松,板,极,构,析,枕,林,枚,果,枝,枢,枣,枪,枯,架,枷,柄,柏,某,染,柔,柜,查,柱,柴,柿,栅,标,栋,栏,树,栖,栗,校,株,样,核,根,格,桀,桂,桅,框,案,桌,桑,档,桥,桨,桩,桶,梁,梅,梦,梨,梭,梯,械,检,棋,棍,棒,棕,棘,棚,森,棺,椁,椅,植,椎,椰,椽,楚,楼,概,榄,榈,榕,榜,榨,榫,榭,榴,榻,槌,槽,模,横,樵,橄,橇,橙,欠,次,欢,欣,欧,欲,款,歇,歌,止,正,此,步,武,歪,死,歼,殊,残,殓,殖,殡,段,殿,毁,毅,母,每,毒,比,毕,毗,毙,毛,毫,毯,氏,民,气,氛,氧,水,永,求,汇,汗,池,污,汹,沃,沉,沐,沙,沛,沟,没,沦,沫,沮,河,油,治,沼,沿,泄,泉,泊,泌,法,泛,泞,泡,波,泣,泥,注,泪,泰,泳,泻,泽,洁,洋,洗,洛,洞,洪,洲,活,洽,派,流,浃,浅,浆,浇,浊,测,济,浏,浑,浓,浦,浩,浪,浮,浴,海,浸,涂,涅,消,涉,涌,涎,润,涨,液,涵,涸,淀,淆,淘,淡,淤,深,混,淹,添,清,渎,渐,渔,渗,渠,渡,渣,温,港,渲,渴,游,湍,湖,湛,湾,湿,溃,溉,源,溜,溢,溪,溺,滋,滑,滚,滞,满,滤,滥,滨,滩,滴,漂,漏,演,漠,漫,漱,潜,潮,澈,澳,激,瀑,灌,火,灭,灯,灰,灵,灼,灾,灿,炉,炎,炬,炭,炮,炸,点,炼,烂,烈,烘,烟,烤,烦,烧,烫,烬,热,烹,焕,焚,焦,焰,然,煌,煤,照,煽,熏,熔,熟,燃,燥,燧,爆,爪,爬,爱,爵,父,爽,片,版,牌,牙,牛,牢,牧,物,牲,牵,特,牺,犁,犯,状,犷,犹,狂,狄,狗,狠,狡,狩,独,狭,狮,狼,猎,猖,猛,猪,猫,献,猴,猾,獗,玄,率,王,玛,玩,玫,环,现,玷,珍,珠,班,球,理,琉,琢,琴,琼,瑙,瑞,瑰,璀,璨,瓜,瓦,瓶,瓷,甘,甚,甜,生,甥,用,甬,田,由,甲,电,男,甸,画,畅,界,畏,畔,留,畜,略,疆,疏,疑,疗,疟,疫,疯,疲,疼,疾,病,症,痊,痒,痛,痹,瘟,瘠,瘦,癖,登,白,百,的,皆,皇,皮,皱,皿,盆,盈,益,盏,盐,监,盖,盗,盘,盛,盟,目,盯,直,相,盼,盾,省,眉,看,真,眠,眩,眯,眼,着,睁,睐,睛,睡,督,睦,睫,睹,睿,瞥,瞧,瞪,瞰,矗,矛,矢,知,短,矮,石,矿,码,砂,砌,砍,研,砖,砝,破,砸,砾,础,硬,确,碌,碍,碎,碑,碰,碱,碳,碾,磨,礁,示,礼,社,祇,祈,祉,祖,祝,神,祥,祭,祷,祸,禁,禄,福,离,禽,秀,私,秃,秆,秋,种,科,秒,秘,秩,积,称,秸,移,秽,稀,程,稍,税,稚,稳,稻,稼,稽,稿,穆,穗,穴,究,穷,穹,空,穿,突,窃,窄,窍,窑,窗,窟,立,竖,站,竞,竟,章,竣,童,竭,端,竿,笑,笔,笛,符,第,笼,等,筏,筑,筒,答,策,筛,筹,签,简,算,管,箭,箱,篇,篙,篡,篮,篷,籍,米,类,籽,粉,粒,粗,粮,粹,精,糊,糕,糖,糟,系,素,索,紧,紫,累,繁,纠,红,纤,约,级,纪,纬,纯,纱,纳,纵,纷,纸,纹,纺,纽,线,练,组,细,织,终,绊,绌,绍,绎,经,绑,结,绕,绘,给,络,绝,统,继,绩,绪,续,绳,维,绵,绸,绽,绿,缀,缆,缉,缓,编,缘,缝,缩,缪,缮,缴,缺,罄,罐,网,罕,罗,罚,罢,罩,罪,置,署,羊,美,羚,羞,羡,群,羽,翠,翻,翼,耀,老,考,者,而,耍,耐,耕,耗,耳,耶,耸,耻,聆,聊,职,联,聚,聪,肆,肉,肋,肌,肚,肠,股,肤,肥,肩,肪,肯,育,肿,胀,胁,胃,胆,背,胎,胜,胞,胡,胳,胶,能,脂,脆,脉,脊,脏,脑,脓,脖,脚,脱,脸,腊,腐,腓,腔,腥,腰,腹,腾,腿,膊,膏,膛,膜,膨,臂,臣,自,臭,至,致,臼,舆,舍,舒,舞,舟,航,般,舰,舱,舵,船,艘,良,艰,色,艳,艺,节,芒,芙,芜,芝,芥,芦,芫,芬,芯,花,芽,苇,苍,苏,若,苦,英,茁,茂,范,茅,茎,茬,草,荒,荡,荣,荫,药,荷,荽,莉,莎,莫,莱,莲,莳,获,菌,菜,菱,菲,萃,萄,萎,萝,营,萨,落,著,葡,葬,葱,蒂,蒙,蒜,蓄,蓝,蓬,蔓,蔬,蔽,蕴,薄,薛,薪,藉,藏,蘸,虏,虐,虑,虔,虚,虫,虬,虱,虽,蚀,蚁,蚂,蚊,蛀,蛇,蛊,蛋,蛙,蛛,蛮,蛰,蜂,蜒,蜗,蜘,蜜,蜿,蝇,蝎,蝗,蝰,蝽,融,螫,螺,蠢,血,衅,行,衔,街,衡,衣,补,表,衰,袋,袍,袖,袤,被,袭,裁,裂,装,裔,裕,裹,西,要,覆,见,观,规,觅,视,览,觉,觊,觎,角,解,触,言,誉,誓,警,计,订,认,讧,讨,让,训,议,记,讲,讳,许,论,讽,设,访,诀,证,评,诅,识,诉,诊,词,译,试,诗,诚,话,诞,询,该,详,语,误,诱,说,诵,请,诸,诺,读,课,谁,调,谈,谊,谋,谍,谓,谕,谢,谨,谬,谱,谷,豆,豌,象,豪,豫,豹,豺,貌,贝,负,贡,财,责,贤,败,账,货,质,贩,贪,贫,购,贱,贵,贷,贸,费,贺,贼,贾,贿,赂,资,赋,赌,赏,赐,赖,赘,赚,赛,赞,赠,赢,赤,赫,走,赴,赶,起,趁,超,越,趋,趟,趣,足,趴,跃,跄,跋,跌,跑,跚,距,跟,跨,路,跳,践,跻,踉,踏,踝,踩,踪,蹂,蹄,蹈,蹒,蹦,蹭,躁,躏,身,躬,躯,躲,躺,车,轨,转,轮,软,轴,轻,载,较,辅,辆,辈,辉,辑,输,辖,辘,辙,辛,辜,辟,辣,辨,辩,辱,边,达,迁,迄,迅,过,迈,迎,运,近,返,还,这,进,远,违,连,迟,迦,迪,迫,迭,述,迷,迹,追,退,送,适,逃,逆,选,逍,透,逐,途,逗,通,逛,逝,速,造,逸,逻,逼,逾,遇,遍,遏,道,遗,遣,遥,遭,遮,遵,避,邀,那,邦,邪,邸,邻,郁,部,都,配,酒,酬,酵,酷,酸,酿,醉,醒,采,释,里,重,野,量,金,鉴,针,钉,钓,钙,钝,钢,钦,钩,钮,钱,钻,铁,铃,铅,铜,铤,铭,银,铸,铺,链,销,锁,锄,锅,锋,锐,错,锚,锛,锡,锤,锥,锭,键,锯,锻,镀,镇,镐,镖,镜,镰,镶,长,门,闪,闭,问,闯,闲,间,闷,闸,闹,闻,阁,阅,阔,队,阱,防,阳,阴,阵,阶,阻,阿,陀,附,际,陆,陋,陌,降,限,陛,陡,院,除,险,陪,陵,陶,陷,隆,随,隐,隔,隙,障,隧,隶,隼,难,雀,雄,雅,集,雇,雌,雏,雕,雨,雪,零,雷,雹,雾,需,霆,震,霍,霜,露,霸,青,静,非,靠,靡,面,革,靶,鞋,鞍,鞠,鞭,韦,韧,韭,音,页,顶,项,顺,须,顽,顾,顿,颁,颂,预,领,颇,颈,频,颖,颗,题,颜,额,颤,风,飘,飞,食,餐,饥,饪,饭,饮,饰,饱,饲,饶,饼,饿,馆,馈,首,香,马,驭,驮,驯,驰,驱,驳,驴,驶,驻,驾,骄,骇,验,骏,骚,骜,骨,骸,髓,高,髦,鬣,鬼,魂,魔,鱼,鲁,鲍,鲜,鲶,鳄,鳍,鸟,鸡,鸣,鸥,鸦,鸵,鹅,鹰,鹿,麦,麻,麾,黄,黎,黏,黑,默,黯,鼎,鼓,鼠,鼻,齐,齿,龄,龙,龛,！,（,）,，,：,；,？"
    font:"data/NotoSansSC-Regular.ttf"
    font_configs [
      { type: FONT_SMALL_PLAIN, size:12, color:0xff180800, bold:false, line_height:15, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_NORMAL_BLACK_ON_LIGHT, size:14, color:0xff390800, bold:false, line_height:16, letter_spacing:0 }
      { type: FONT_NORMAL_WHITE_ON_DARK, size:14, color:0xfff7deb5, bold:true, line_height:16, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_NORMAL_YELLOW, size:14, color:0xffffce08, bold:true, line_height:16, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_NORMAL_BLUE, size:14, color:0xff00efde, bold:true, line_height:16, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_LARGE_BLACK_ON_LIGHT, size:18, color:0xff000000, bold:false, line_height:20, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_LARGE_BLACK_ON_DARK, size:18, color:0xff000000, bold:false, line_height:20, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_SMALL_OUTLINED, size:12, color:0xffffffff, bold:false, line_height:15, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_NORMAL_BLACK_ON_DARK, size:14, color:0xff210000, bold:false, line_height:16, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_SMALL_SHADED, size:12, color:0xffffffff, bold:true, line_height:15, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
      { type: FONT_MENU_BLACK_ON_LIGHT, size:18, color:0xff000000, bold:false, line_height:20, letter_spacing:0, shared_raster:true, raster_of:FONT_NORMAL_BLACK_ON_LIGHT }
    ]
  }
  // <<< zh-language-pack
]
