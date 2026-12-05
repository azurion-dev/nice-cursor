package cursor;

import openfl.geom.ColorTransform;

#if haxeui
import haxe.ui.Toolkit;
import haxe.ui.backend.flixel.CursorHelper;
#end

import lime.app.Future;

import openfl.Assets;
import openfl.display.BitmapData;

import flixel.FlxG;
import flixel.util.FlxColor;

import cursor.config.*;

/**
 * Controles estáticos para mostrar, esconder e estilizar o cursor customizado.
 *
 * COMO TROCAR AS IMAGENS:
 * - Substitua os PNGs em assets/images/cursor/  (mais fácil)
 * - Ou edite os paths em CursorConstants
 * - Ou use setCustomConfig() / loadCustom() para qualquer imagem em runtime
 */
@:nullSafety
class Cursor
{
	/**
	 * Estilo atual. Ao atribuir, carrega a imagem sincronamente.
	 * null não muda o estilo; use unload() para remover o gráfico.
	 */
	public static var cursorStyle(default, set):Null<CursorStyle> = null;

	@:noCompletion
	static inline function set_cursorStyle(value:Null<CursorStyle>):Null<CursorStyle>
	{
		if (value != null && cursorStyle != value)
		{
			cursorStyle = value;
			loadCursorGraphicSync(cursorStyle);
		}
		return cursorStyle;
	}

	/**
	 * Visibilidade do cursor.
	 */
	@:isVar
	public static var visible(get, set):Bool = false;

	@:noCompletion
	static inline function get_visible():Bool
	{
		return FlxG.mouse.visible;
	}

	@:noCompletion
	static inline function set_visible(value:Bool):Bool
	{
		FlxG.mouse.visible = value;
		cursorStyle = (value) ? Default : null;
		return visible = value;
	}

	// Caches por estilo (um bitmap por estilo — isso é só cache, não limitação de imagem)
	static var cacheCursorDefault:Null<BitmapData> = null;
	static var cacheCursorPointer:Null<BitmapData> = null;
	static var cacheCursorGrab:Null<BitmapData> = null;
	static var cacheCursorCross:Null<BitmapData> = null;
	static var cacheCursorText:Null<BitmapData> = null;
	static var cacheCursorLoading:Null<BitmapData> = null;

	/** Cache de configs customizadas por estilo (sobrescreve o padrão de CursorConstants). */
	static var customConfigs:Map<CursorStyle, CursorConfig> = new Map();

	// -------------------------------------------------------------------------
	// API pública
	// -------------------------------------------------------------------------

	public static inline function show():Void
	{
		visible = true;
	}

	public static inline function hide():Void
	{
		visible = false;
	}

	public static inline function toggle():Void
	{
		if (!visible) show();
		else hide();
	}

	/**
	 * Define uma config customizada para um estilo.
	 * A partir daí esse estilo usa a imagem/offsets/cor que você passou.
	 *
	 * Exemplo:
	 *   Cursor.setCustomConfig(CursorStyle.Pointer, {
	 *       graphic: "assets/meu-jogo/cursor-legal.png",
	 *       color: 0xFFFFFFFF,
	 *       scale: 1.5,
	 *       xOffset: 0,
	 *       yOffset: 0
	 *   });
	 *   Cursor.cursorStyle = CursorStyle.Pointer;
	 */
	public static function setCustomConfig(style:CursorStyle, config:CursorConfig):Void
	{
		customConfigs.set(style, config);
		// limpa o cache desse estilo pra forçar reload
		clearCacheFor(style);
		if (cursorStyle == style)
			loadCursorGraphicSync(style);
	}

	/**
	 * Remove a config customizada de um estilo (volta pro padrão de CursorConstants).
	 */
	public static function clearCustomConfig(style:CursorStyle):Void
	{
		customConfigs.remove(style);
		clearCacheFor(style);
		if (cursorStyle == style)
			loadCursorGraphicSync(style);
	}

	/**
	 * Carrega qualquer imagem como cursor na hora (sem precisar de CursorStyle).
	 * Útil se você quiser cursors extras além dos 6 padrões.
	 *
	 * Exemplo:
	 *   Cursor.loadCustom({
	 *       graphic: "assets/images/meu-cursor.png",
	 *       scale: 1,
	 *       xOffset: 2,
	 *       yOffset: 2
	 *   });
	 */
	public static function loadCustom(config:CursorConfig, async:Bool = false):Void
	{
		if (async)
		{
			var future:Future<BitmapData> = Assets.loadBitmapData(config.graphic);
			future.onComplete((bmp:BitmapData) -> {
				applyColor(bmp, config.color);
				loadGraphic(bmp, config);
			});
		}
		else
		{
			var bmp:BitmapData = Assets.getBitmapData(config.graphic);
			applyColor(bmp, config.color);
			loadGraphic(bmp, config);
		}
	}

	public static inline function unload():Void
	{
		FlxG.mouse.unload();
	}

	// -------------------------------------------------------------------------
	// Internos
	// -------------------------------------------------------------------------

	static inline function loadCursorGraphicSync(style:Null<CursorStyle>):Void
	{
		loadCursorGraphic(style, false);
	}

	static inline function loadCursorGraphicAsync(style:Null<CursorStyle>):Void
	{
		loadCursorGraphic(style, true);
	}

	@:noCompletion
	static function loadCursorGraphic(style:Null<CursorStyle>, async:Bool = false):Void
	{
		if (style == null)
		{
			unload();
			return;
		}

		var data:Null<CursorData> = getDataFor(style);
		if (data == null)
		{
			unload();
			return;
		}

		if (data.cache != null)
		{
			loadGraphic(data.cache, data.config);
			return;
		}

		if (async)
		{
			var future:Future<BitmapData> = Assets.loadBitmapData(data.config.graphic);
			future.onComplete((bmp:BitmapData) -> {
				data.set(bmp);
				applyColor(bmp, data.config.color);
				loadGraphic(bmp, data.config);
			});
		}
		else
		{
			var bitmapData:BitmapData = Assets.getBitmapData(data.config.graphic);
			data.set(bitmapData);
			applyColor(bitmapData, data.config.color);
			loadGraphic(bitmapData, data.config);
		}
	}

	static function getDataFor(style:CursorStyle):Null<CursorData>
	{
		// prioridade: config customizada > config padrão de CursorConstants
		var config:CursorConfig = switch (style)
		{
			case Default:  customConfigs.exists(Default)  ? customConfigs.get(Default)  : CursorConstants.CURSOR_DEFAULT_CONFIG;
			case Pointer:  customConfigs.exists(Pointer)  ? customConfigs.get(Pointer)  : CursorConstants.CURSOR_POINTER_CONFIG;
			case Grab:     customConfigs.exists(Grab)     ? customConfigs.get(Grab)     : CursorConstants.CURSOR_GRAB_CONFIG;
			case Cross:    customConfigs.exists(Cross)    ? customConfigs.get(Cross)    : CursorConstants.CURSOR_CROSS_CONFIG;
			case Text:     customConfigs.exists(Text)     ? customConfigs.get(Text)     : CursorConstants.CURSOR_TEXT_CONFIG;
			case Loading:  customConfigs.exists(Loading)  ? customConfigs.get(Loading)  : CursorConstants.CURSOR_LOADING_CONFIG;
		};

		return switch (style)
		{
			case Default:
				{ cache: cacheCursorDefault,  config: config, set: (bmp) -> cacheCursorDefault  = bmp };
			case Pointer:
				{ cache: cacheCursorPointer,  config: config, set: (bmp) -> cacheCursorPointer  = bmp };
			case Grab:
				{ cache: cacheCursorGrab,     config: config, set: (bmp) -> cacheCursorGrab     = bmp };
			case Cross:
				{ cache: cacheCursorCross,    config: config, set: (bmp) -> cacheCursorCross    = bmp };
			case Text:
				{ cache: cacheCursorText,     config: config, set: (bmp) -> cacheCursorText     = bmp };
			case Loading:
				{ cache: cacheCursorLoading,  config: config, set: (bmp) -> cacheCursorLoading  = bmp };
		};
	}

	static function clearCacheFor(style:CursorStyle):Void
	{
		switch (style)
		{
			case Default:  cacheCursorDefault  = null;
			case Pointer:  cacheCursorPointer  = null;
			case Grab:     cacheCursorGrab     = null;
			case Cross:    cacheCursorCross    = null;
			case Text:     cacheCursorText     = null;
			case Loading:  cacheCursorLoading  = null;
		}
	}

	static function applyColor(bmp:BitmapData, color:Null<FlxColor>):Void
	{
		if (color == null) return;
		// Não usa bmp.color = ... porque isso muda o contorno também.
		var ct:ColorTransform = new ColorTransform(color.redFloat, color.greenFloat, color.blueFloat);
		bmp.colorTransform(bmp.rect, ct);
	}

	static function loadGraphic(graphic:BitmapData, config:CursorConfig):Void
	{
		config.color ??= FlxColor.WHITE;
		config.scale ??= 1;
		config.xOffset ??= 0;
		config.yOffset ??= 0;

		FlxG.mouse.load(graphic, config.scale, config.xOffset, config.yOffset);
	}

	#if haxeui
	public static function init():Void
	{
		Toolkit.init();
		registerHaxeUICursors();
		Toolkit.styleSheet.parse(Assets.getText('${CursorConstants.ASSETS_PATH}/styles/window.css'));
	}

	public static function registerHaxeUICursors():Void
	{
		CursorHelper.useCustomCursors = true;

		registerHaxeUICursor('default',  getConfig(Default));
		registerHaxeUICursor('pointer',  getConfig(Pointer));
		registerHaxeUICursor('grab',     getConfig(Grab));
		registerHaxeUICursor('cross',    getConfig(Cross));
		registerHaxeUICursor('text',     getConfig(Text));
		registerHaxeUICursor('loading',  getConfig(Loading));

		// fallbacks de resize/move usam o default
		var def = getConfig(Default);
		registerHaxeUICursor('ew-resize',   def);
		registerHaxeUICursor('ns-resize',   def);
		registerHaxeUICursor('nesw-resize', def);
		registerHaxeUICursor('nwse-resize', def);
		registerHaxeUICursor('move',        def);
	}

	static function getConfig(style:CursorStyle):CursorConfig
	{
		return customConfigs.exists(style) ? customConfigs.get(style) : switch (style)
		{
			case Default:  CursorConstants.CURSOR_DEFAULT_CONFIG;
			case Pointer:  CursorConstants.CURSOR_POINTER_CONFIG;
			case Grab:     CursorConstants.CURSOR_GRAB_CONFIG;
			case Cross:    CursorConstants.CURSOR_CROSS_CONFIG;
			case Text:     CursorConstants.CURSOR_TEXT_CONFIG;
			case Loading:  CursorConstants.CURSOR_LOADING_CONFIG;
		};
	}

	public static function registerHaxeUICursor(id:String, config:CursorConfig):Void
	{
		config.color ??= FlxColor.WHITE;
		config.scale ??= 1;
		config.xOffset ??= 0;
		config.yOffset ??= 0;

		CursorHelper.registerCursor(id, config.graphic, config.scale, config.xOffset, config.yOffset);
	}
	#end
}
