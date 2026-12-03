package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.ui.Mouse;
	import flash.ui.Keyboard;
	import flash.events.KeyboardEvent;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import com.greensock.TweenNano;
	import flash.display.Loader;
	import flash.display.Sprite;
	import flash.system.System;
	
	public class VideoPlayer extends MovieClip {
		
		var posX:Number;
		var posY:Number;
		var ancho:Number;
		var alto:Number;
		var timeout:Number;
		var defposX:Number;
		var defposY:Number;
		var defancho:Number;
		var defalto:Number;
		var deftimeout:Number=1;
		var ruta:String;
		var doc:XMLDocument;
		var currentNode:XMLNode;
		var listaNodos:Array=new Array();
		var listaTeclas:Array=new Array();
		var currentIndex:Number=-1;
		var loader:URLLoader=new URLLoader();
		var teclaAvanzar:String="";
		var teclaRetroceder:String="";
		var preLoading:Number=0;
		
		var server:String=null; //"XXX-XXX-XXX (private IP)";
		var port:String="6789";
		
		var imagen1:Loader=null;
		var imagen2:Loader=null;
		var imagenActual:Loader=null;
		var videoPlaying:Boolean=false;
		var videoFullscreen:Boolean=false;
		var VLC:Boolean=false;
		
		var pid:Number=-1;
		var oldpid:Number=-1;
		
		var lastItem:Number=-1;
		const ITEM_HIDE=0;
		const ITEM_IMAGEN1=1;
		const ITEM_IMAGEN2=2;
		const ITEM_VIDEO=3;
		const ITEM_EXEC=4;
		
		public function VideoPlayer() {
			// constructor code
			ssCore.init();
			ssDefaults.synchronousCommands = true;
			
			Mouse.hide();
			addEventListener(Event.ADDED_TO_STAGE, init);
			ssCore.Win.setStageAlign({align:"TL"});
			ssCore.Win.setPosition({x:0, y:0});
			ssCore.Win.setSize({width:0, height:0});
			
			//imagenLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, imagePreReady); //Event.COMPLETE
			//imagen2.contentLoaderInfo.addEventListener(Event.COMPLETE, imagePreReady);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			var command = ssGlobals.ssCmdLine;
			var commands:Array=new String(command).split(" ");
			
			// cargar archivo xml
			ruta=commands[0];
			ttrace("init: "+ruta);
			ssCore.Win.setCaption({text:ruta});
			if (ruta!=null && ruta!="null") {
				loader.addEventListener(Event.COMPLETE, cargarXML);
				loader.load(new URLRequest(ruta));
			} else ssCore.App.quit();
			
			// recibir Eventos de Teclado
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
		}

		public function cargarXML(e:Event=null) {
			loader.removeEventListener(Event.COMPLETE, cargarXML);
			ttrace("cargando xml...");
			
			doc=new XMLDocument(loader.data);
			currentNode=doc.firstChild;
			
			// parametros generales
			var vis:Boolean=true;
			var preload:Boolean=false;
			ttrace(currentNode.localName);
			if (currentNode.localName=="general") {
				if (currentNode.attributes.title!=null) ssCore.Win.setCaption({text:currentNode.attributes.title});
				if (currentNode.attributes.server!=null) server=String(currentNode.attributes.server);
				if (currentNode.attributes.port!=null) port=String(currentNode.attributes.port);
				if (currentNode.attributes.x!=null) defposX=Number(currentNode.attributes.x);
				if (currentNode.attributes.y!=null) defposY=Number(currentNode.attributes.y);
				if (currentNode.attributes.w!=null) defancho=Number(currentNode.attributes.w);
				if (currentNode.attributes.h!=null) defalto=Number(currentNode.attributes.h);
				if (currentNode.attributes.timeout!=null) deftimeout=Number(currentNode.attributes.timeout);
				if (currentNode.attributes.avanzar!=null) teclaAvanzar=(currentNode.attributes.avanzar);
				if (currentNode.attributes.retroceder!=null) teclaRetroceder=(currentNode.attributes.retroceder);
				if (currentNode.attributes.visible!=null) vis=Boolean(currentNode.attributes.visible);
				if (currentNode.attributes.preload!=null) preload=Boolean(currentNode.attributes.preload);
			}
			
			ttrace("defaults = x:"+defposX+" y:"+defposY+" w:"+defancho+" h:"+defalto);
			// mostrar/ocultar el player, inicialmente
			//if (vis) ssCore.Win.show(); else ssCore.Win.hide();
			if (vis) currentIndex=0;
			
			// rellenar lista de nodos
			currentNode=currentNode.firstChild;
			while (currentNode!=null) {
				if (currentNode.localName=="image" || currentNode.localName=="exec" || currentNode.localName=="video" || currentNode.localName=="hide") {
					listaNodos.push(currentNode.cloneNode(true));
					listaTeclas.push(String(currentNode.attributes.tecla).toLowerCase());
				}
				currentNode=currentNode.nextSibling;
			}
			
			// ir creando player de video
			var r = ssCore.ActiveX.isRegistered({progId:"VideoLAN.VLCPlugin"});
    		if (r.result != "TRUE")
    		{
        		//ssCore.App.showMsgBox({prompt:"A required ActiveX control is not registered: VideoLAN.VLCPlugin", icon:"critical"});
    		} else {
				r=ssCore.ActiveX.createObject({object:"vlc", progId:"VideoLAN.VLCPlugin"});
				ssCore.vlc.setPosition({x:0, y:0});
				ssCore.vlc.setVisible({visible:"false"}); 
				ssCore.ActiveX.setProperty({object:"vlc", property:"Toolbar", value:"false"});
				ssCore.vlc.setNotify({event:"MediaPlayerEndReached"}, {callback:"onCompleteVideo", scop:this});
				VLC=true;
			}
			if (!VLC) {
				// preparar visor de video nativo
				ssCore.WMVideo.setVersion({version:"9"}); // WMP 7,8,9,10
				ssCore.WMVideo.setPosition({x:0, y:0});
				ssCore.WMVideo.setSize({width:0, height:0});
				ssCore.WMVideo.setNotify({event:"onComplete"}, {callback:"onCompleteVideo", scope:this});
				ssCore.WMVideo.setNotify({event:"onStart"}, {callback:"inicioVideo", scope:this});
			}
			
			// preparar visor de Imagen
			imagen1=new Loader();
			imagen1.visible=false;
			imagen1.x=0;
			imagen1.y=0;
			this.addChild(imagen1);
			imagen2=new Loader();
			imagen2.visible=false;
			imagen2.x=0;
			imagen2.y=0;
			this.addChild(imagen2);
			imagenActual=imagen1;
			
			if (this.server!=null && this.port!=null) {
				// conectar con servidor en puerto local 6789
				ssCore.TCP.setNotify( {event:"onConnect"} ,{callback:"onConnect"} );
				ssCore.TCP.setNotify( {event:"onReceive"} ,{callback:"onReceive"} );
				ssCore.TCP.setNotify( {event:"onDisconnect"} ,{callback:"onDisconnect"} );
	
				ssCore.TCP.open({destination:server, port:port}, {callback:"onOpenFailed", scope:this});
				
				// registrar "onQuit" para cerrar conexion TCP
				ssCore.App.setNotify({event:"onQuit"}, {callback:onQuit});
			}
			
			// PRELOAD
			if (preload) {
				doPreload();
			} else finInit();
		}
		
		public function finInit() {
			// iniciar
			if (currentIndex>=0) {
				cargarNodo(currentIndex);
			}
		}
		
		public function doPreload() {
			for (var i:int=0;i<listaNodos.length;i ++) {
				var temp:XMLNode=(listaNodos[i] as XMLNode);
				if (temp.localName=="image") {
					var tl:Loader = new Loader();
					preLoading++; // incrementar contador de archivos en precarga
					tl.contentLoaderInfo.addEventListener(Event.COMPLETE, partialPreload);
					ttrace("preload: "+temp.attributes.url);
					tl.load(new URLRequest(temp.attributes.url));
				}
			}
			ttrace("total: "+preLoading);
			esperarPreload();
		}
		
		public function esperarPreload() {
			ttrace("Preloading pendientes: "+preLoading);
			if (preLoading>0) TweenNano.delayedCall(1,esperarPreload);
			else finInit();
		}
		
		public function partialPreload(e:Event) {
			// archivo en precarga finalizado
			ttrace("complete");
			preLoading--; // descontar de los pendientes
		}
		
		public function onConnect(ret_obj, cb_obj, err_obj)
		{
				ttrace("Socket to '" + ret_obj.result + "' is connected.");
		} 
		
		public function onDisconnect(ret_obj, cb_obj, err_obj)
		{
			ttrace("Disconnect");
			ssCore.App.quit();
		} 
		
		
		public function onOpenFailed(return_obj, callback_obj, error_obj)
		{
			if (!return_obj.success)
			{
				ssDebug.trace("server is not listening");
			}
			ssCore.TCP.close({});
			
			// try again
			ssCore.TCP.open({destination:server, port:port}, {callback:"onOpenFailed", scope:this});
		}

		public function onReceive(ret_obj, cb_obj, err_obj)
		{
			ttrace("Receive: '" + ret_obj.result + "'");
			var res:String = String(ret_obj.result);
			for (var i:int=0;i<res.length;i++) {
				var code:Number = res.charCodeAt(i);
				this.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,true,false,code));
			}
			//this.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,true,false,String(ret_obj.result).charCodeAt()));
		} 

		
		public function cargarNodo(index:Number) {
			if (index>=listaNodos.length) index=0; // loop
			currentNode=(listaNodos[index] as XMLNode);
			ttrace("cargarNodo: "+currentNode.localName);
			if (currentNode!=null) {
				// leer parametros generales
				posX=defposX; posY=defposY;
				ancho=defancho; alto=defalto;
				timeout=deftimeout;
				if (currentNode.attributes.x!=null) posX=currentNode.attributes.x;
				if (currentNode.attributes.y!=null) posY=currentNode.attributes.y;
				if (currentNode.attributes.w!=null) ancho=Number(currentNode.attributes.w);
				if (currentNode.attributes.h!=null) alto=Number(currentNode.attributes.h);
				if (currentNode.attributes.timeout!=null) timeout=Number(currentNode.attributes.timeout);
				// ejecutar nodo
				if (currentNode.localName=="image") {
					NodoImagen();
				} else if (currentNode.localName=="video") {
					NodoVideo();
				} else if (currentNode.localName=="hide") {
					NodoHide();
				} else if (currentNode.localName=="exec") {
					NodoExec();
				}
			}
		}
		
		public function EsconderAnterior(nuevoEstado:Number=-1) {
			ttrace("Esconder Anterior (lastItem:"+lastItem+") nuevoEstado: "+nuevoEstado);
			if (lastItem==ITEM_HIDE) {
				// no hacer nada
			} else if (lastItem==ITEM_IMAGEN1) {
					imagen1.visible=false;
					imagen1.unloadAndStop(true);		
					imagen1.load(new URLRequest("negro.jpg"));	
			} else if (lastItem==ITEM_IMAGEN2) {
					imagen2.visible=false;
					imagen2.unloadAndStop(true);
					imagen2.load(new URLRequest("negro.jpg"));	
			} else if (lastItem==ITEM_VIDEO) {
				if (nuevoEstado!=ITEM_VIDEO) { // si voy de Video a Video, no ocultar nada
					// ocultar video
					if (VLC) {
						if (videoFullscreen) r=ssCore.ActiveX.callMethod({object:"vlc", method:"video.toggleFullscreen"});
						videoFullscreen=false;
						
						ssCore.vlc.setVisible({visible:"false"});
						ttrace("parar");
						var r=ssCore.ActiveX.callMethod({object:"vlc", method:"playlist.stop"});
						ttrace("success: "+r.success+"      result: "+r.result+"  ("+r+")     error: "+r.Error.description);
						r=ssCore.ActiveX.callMethod({object:"vlc", method:"playlist.clear"});
						ttrace("success: "+r.success+"      result: "+r.result+"  ("+r+")     error: "+r.Error.description);
					} else {
						if (videoPlaying) ssCore.WMVideo.stop(); // por si tenia algo enmarcha
						ssCore.WMVideo.setSize({width:0, height:0});
					}
					videoPlaying=false;
				}
			} else if (lastItem==ITEM_EXEC) {
				if (nuevoEstado==ITEM_EXEC) { // si voy de Exec a Exec, matar el antiguo pid
					killExec(oldpid);
					oldpid=-1;
				} else {
					killExec(pid); // si salgo de Exec, matar el actual pid
					pid=-1;
				}
			}
			
			lastItem=nuevoEstado;
			
			// ajustar nuevoEstado
			if (lastItem==ITEM_HIDE) {
				// ya se aplico instantaneamente
			} else if (lastItem==ITEM_IMAGEN1 || lastItem==ITEM_IMAGEN2) {
				ssCore.Win.setPosition({x:posX, y:posY});
				ssCore.Win.setSize({width:ancho, height:alto});
				if (lastItem==ITEM_IMAGEN1) {
					imagen1.width=ancho; imagen1.height=alto;
					imagen1.visible=true;
				} else {
					imagen2.width=ancho; imagen2.height=alto;
					imagen2.visible=true;
				}
			} else if (lastItem==ITEM_VIDEO) {
				//ssCore.Win.setPosition({x:posX, y:posY});
				//ssCore.Win.setSize({width:ancho, height:alto});
				//ssCore.ActiveX.bringToFront({object:"vlc"});
				ssCore.vlc.setVisible({visible:"true"}); 
			} else if (lastItem==ITEM_EXEC) {
				// externo, el tamaño (a cero) ya se aplicó instantaneamente
			}

			flash.system.System.gc();	// para ayudar tras cualquier eliminacion (por si acaso)
		}
		
		public function NodoImagen() {
			ttrace(currentNode.attributes.url);
			imagenActual.unloadAndStop(true); // si tenia algo, que lo olvide
			//imagen1=new Loader();
			imagenActual.contentLoaderInfo.addEventListener(Event.COMPLETE, imagePreReady);
			imagenActual.load(new URLRequest(currentNode.attributes.url));	
			
			if (imagenActual==imagen1) {
				imagenActual=imagen2; 
				TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_IMAGEN1]);
			} else {
				imagenActual=imagen1;
				TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_IMAGEN2]);
			}
			/*
			if (imagenActual1) {
				if (imagen1!=null) imagen1.unloadAndStop(true);
				//if (imagen1!=null) imagen1.unload();
				imagen1=new Loader();
				imagen1.contentLoaderInfo.addEventListener(Event.COMPLETE, imagePreReady);
				imagen1.load(new URLRequest(currentNode.attributes.url));			
			} else {
				if (imagen2!=null) imagen2.unloadAndStop(true);
				
				//if (imagen2!=null) imagen2.unload();
				imagen2=new Loader();
				imagen2.contentLoaderInfo.addEventListener(Event.COMPLETE, imagePreReady);
				imagen2.load(new URLRequest(currentNode.attributes.url));			
			}
			imagenActual1!=imagenActual1;
			//*/
		}
		
		public function NodoExec() {
			ttrace(currentNode.attributes.url);
			// ejecutar el "exec"
			// url (ruta de inicio)
			// cmd (comando)
			// params (parametros al comando)
			oldpid=pid; // por si acaso el item anterior era un exec
			var ret=ssCore.Shell.execute({path:currentNode.attributes.url+"/"+currentNode.attributes.cmd, arguments:currentNode.attributes.params, winState:"hidden"});
			pid=ret.pid;
			//ssCore.Shell.execute({path:"windows://notepad.exe", arguments:"startdir://file.txt"});
			// esperar un delay (para que inicie comodamente)
			// y ocultar lo que hubiera de antes
			TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_EXEC]);
		}
		
		public function killExec(matarpid:Number = -1) {
			if (pid!=-1) {
				ssCore.SysTools.killProcess( {processId:pid} );
			}
		}
		
		public function NodoVideo() {
			if (!VLC) { // usar WMVideo nativo de northcode
				if (videoPlaying) ssCore.WMVideo.stop(); // por si tenia algo enmarcha
				ttrace(currentNode.attributes.url);
				ssCore.WMVideo.setResource({resource:currentNode.attributes.url});
				ssCore.WMVideo.play();
				videoPlaying=true;
			} else { // usar VLC a traves de ActiveX
				ttrace("nodo video por VLC");
				//EsconderAnterior(ITEM_VIDEO);
				//if (videoPlaying) {}; // detener el anterior, por si tenia algo enmaarcha
				ssCore.Win.setPosition({x:posX, y:posY});
				ssCore.Win.setSize({width:ancho, height:alto});
				ssCore.vlc.setSize({width:ancho, height:alto});
				videoPlaying=true;
				ttrace("-----");
				var r;
				r=ssCore.ActiveX.callMethod({object:"vlc", method:"playlist.clear"});
				ttrace("success: "+r.success+"      result: "+r.result+"  ("+r+")     error: "+r.Error.description);
				r=ssCore.ActiveX.callMethod({object:"vlc", method:"playlist.add", uri:"file:///"+currentNode.attributes.url});
				ttrace("success: "+r.success+"      result: "+r.result+"  ("+r+")     error: "+r.Error.description);
				r=ssCore.ActiveX.callMethod({object:"vlc", method:"playlist.playItem", itemId:r.result});
				ttrace("success: "+r.success+"      result: "+r.result+"  ("+r+")     error: "+r.Error.description);
				if (currentNode.attributes.volumen!=null) {
					ttrace("volume: "+currentNode.attributes.volumen);
					r=ssCore.ActiveX.setProperty({object:"vlc", property:"Volume", value:currentNode.attributes.volumen});
					ttrace("success: "+r.success+"      result: "+r.result+"     error: "+r.Error.description);
				}
				if (currentNode.attributes.fullscreen!=null) {
					if (!videoFullscreen) {
						//r=ssCore.ActiveX.getProperty({object:"vlc", method:"video.toggleFullscreen"});
						r=ssCore.ActiveX.callMethod({object:"vlc", method:"video.toggleFullscreen"});
						ttrace("success: "+r.success+"      result: "+r.result+"     error: "+r.Error.description);
					}
					videoFullscreen=true;
				}
				videoPlaying=true;
			}
			TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_VIDEO]);
		}
		
		public function NodoHide(killExe:Boolean = true) {
			//ssCore.Win.hide();
			// esconder a 0 pixels
			ttrace("NodoHide");
			EsconderAnterior(ITEM_HIDE); // no hay nada que cargar, esconder anterior inmediatamente
			//TweenNano.delayedCall(1,EsconderAnterior,ITEM_HIDE);
			ssCore.Win.setSize({width:0, height:0});
			ssCore.Win.setPosition({x:0, y:0});
		}
		
		public function imagePreReady(e:Event=null) {
			//TweenNano.delayedCall(1,imageReady);
			imageReady();
		}
		
		public function imageReady(e:Event=null) {
			ttrace("imageReady");
			
			//imagen.width=ancho;
			//imagen.height=alto;
			//imagenActual.visible=true;
			// la pos y tamaño final, se aplican cuando se esconda el anterior
			//ssCore.Win.setPosition({x:posX, y:posY});
			//ssCore.Win.setSize({width:ancho, height:alto});
			
			// alterar proximo loader de imagen a usar
			if (e.target==imagen1) {
			//if (imagenActual1) {
				//imagenActual=imagen2;
				imagen1.contentLoaderInfo.removeEventListener(Event.COMPLETE, imagePreReady);
				TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_IMAGEN1]);
			} else {
				//imagenActual=imagen;
				imagen2.contentLoaderInfo.removeEventListener(Event.COMPLETE, imagePreReady);
				TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_IMAGEN2]);
			}
		}
		
		public function inicioVideo(ret_obj, cb_obj, err_obj) {
			TweenNano.delayedCall(0.1,showVideo);
		}
		
		public function showVideo() {
			ttrace("Show Video");
			TweenNano.delayedCall(timeout,EsconderAnterior,[ITEM_VIDEO]);
			ssCore.WMVideo.setPosition({x:0, y:0});
			ssCore.WMVideo.setSize({width:ancho, height:alto});
			// la pos y tamaño final, se aplican cuando se esconda lo anterior
			//ssCore.Win.setPosition({x:posX, y:posY});
			//ssCore.Win.setSize({width:ancho, height:alto});
		}
		
		public function onCompleteVideo(ret_obj, cb_obj, err_obj) {
			ttrace("Complete video");
			if (videoPlaying) {
				videoPlaying=false;
				//if (currentNode.attributes.next!=null) {
					if (Boolean(currentNode.attributes.next)) {
						// continue true
						// avanzar al siguiente nodo
							currentIndex++;
							cargarNodo(currentIndex);
					//} else {
						// continue false
						// pasar a invisible
						//NodoHide();
						// mantener en pausa
					}
				//}
				if (currentNode.attributes.callback!=null) {
					ssCore.TCP.sendMsg({data:currentNode.attributes.callback});
				}
			}
		} 
		
		public function ServerSend(datos:String) {
			ssCore.TCP.sendMsg({data:datos});
		}

		public function onQuit(ret_obj, cb_obj, err_obj)
		{
			ssCore.TCP.close();
			ssCore.App.forceQuit();
		} 

		
		public function ttrace(texto:String) {
			ssCore.App.trace({text:texto});
			trace(texto);
		}
		
		public function tecla(e:KeyboardEvent) {
			var update:Boolean=false;
			var teclaString:String=String.fromCharCode(e.charCode).toLowerCase();
			if (teclaString == teclaAvanzar) {currentIndex++; update=true;}
			if (teclaString == teclaRetroceder) {currentIndex--; update=true;}
			if (!update) { // buscar entre nodos
				var i:Number=0;
				while (i<listaTeclas.length) {
					if (teclaString==listaTeclas[i]) {
						currentIndex=i;
						update=true;
						break;
					}
					i++;
				}
			}
			if (update) {
				if (currentIndex>=listaNodos.length) currentIndex=0;
				if (currentIndex<0) currentIndex=listaNodos.length-1;
				cargarNodo(currentIndex);
			}
		}
	}
	
}
