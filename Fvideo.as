package  {
	
	import flash.display.MovieClip;
        import flash.display.LoaderInfo;
        import flash.events.Event;
		import flash.events.MouseEvent;
		import flash.events.NetStatusEvent;
        import flash.media.Video;
        import flash.net.NetStream;
        import flash.net.NetConnection;
		import flash.events.AsyncErrorEvent;
		import flash.media.SoundTransform;
	
	
	public class Fvideo extends MovieClip {
		
		public var ns:NetStream;
		public var video:Video;
		
		public function Fvideo() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			
			var nc:NetConnection = new NetConnection();
			nc.connect(null);
			ns = new NetStream(nc);
			ns.client=this;
			ns.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorEventHandler);
			ns.addEventListener(NetStatusEvent.NET_STATUS, statusHandler);
		
			//ns.soundTransform=new SoundTransform(0);
			
			this.videoPlay();
		}
		
		
		public function onMetaData(infoObject:Object):void {
			if (video==null) {
				video = new Video(infoObject.width, infoObject.height);
				addChild(video);
				video.attachNetStream(ns);
				ns.seek(0);
				ns.play();
				//ns.soundTransform=new SoundTransform(1);
			}
		}
		
		public function asyncErrorEventHandler(event:AsyncErrorEvent):void {
			// ignore
		}
		
		
		public function statusHandler(e:NetStatusEvent) {
			switch (e.info.code) {
				case "NetStream.Play.Stop" : {
					//Playback has stopped.
					ns.seek(0); // rewind
					ns.play(0);
				}
			}
		}
		
		
		public function getFilename(withExtension:Boolean):String {
		 	var filename:String;
		  	var myUrl:String = unescape(LoaderInfo(this.loaderInfo).url);
			var mainUrl:String = unescape(LoaderInfo(this.loaderInfo).loaderURL);
		  	if (withExtension) {
				  filename = myUrl.substring(mainUrl.lastIndexOf("/")+1, myUrl.length);
		  	} else {
				  filename = myUrl.substring(mainUrl.lastIndexOf("/")+1, myUrl.lastIndexOf("."));
		  	}
		  	return filename;
		}
		
		public function videoPlay() {
			ns.seek(0);
			ns.play(getFilename(false)+".flv");
		}

	}
	
}
