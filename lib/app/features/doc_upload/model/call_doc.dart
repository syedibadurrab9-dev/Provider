class CallDoc {
  bool isProvider;
  String url;

  CallDoc({required this.isProvider, required this.url});

  // Convert a CallDoc instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'isProvider': isProvider,
      'url': url,
    };
  }

  factory CallDoc.fromJson(Map<String, dynamic> json) {
    return CallDoc(
      isProvider: json['isProvider'] as bool,
      url: json['url'] as String,
    );
  }
}
