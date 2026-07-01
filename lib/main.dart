import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const CajaApp());

class CajaApp extends StatelessWidget {
  const CajaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caja de Herramientas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomeView(),
    );
  }
}

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  const AppScaffold({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Text('Caja de Herramientas',
                  style: TextStyle(color: Colors.white, fontSize: 22)),
            ),
            _navTile(context, 'Inicio', const HomeView(), Icons.home),
            _navTile(context, 'Género', const GenderView(), Icons.person),
            _navTile(context, 'Edad', const AgeView(), Icons.cake),
            _navTile(context, 'Universidades', const UniversitiesView(), Icons.school),
            _navTile(context, 'Clima RD', const WeatherView(), Icons.wb_sunny),
            _navTile(context, 'Pokémon', const PokemonView(), Icons.catching_pokemon),
            _navTile(context, 'Noticias WP', const NewsView(), Icons.newspaper),
            _navTile(context, 'Acerca de', const AboutView(), Icons.info),
          ],
        ),
      ),
      body: body,
    );
  }

  ListTile _navTile(BuildContext context, String label, Widget page, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigo),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Inicio',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.purple],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Card(
            elevation: 20,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            margin: const EdgeInsets.all(20),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/toolbox.jpg',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Caja de Herramientas',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'App multivista con varias utilidades.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Selecciona una opción en el menú',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GenderView extends StatefulWidget {
  const GenderView({super.key});
  @override
  State<GenderView> createState() => _GenderViewState();
}

class _GenderViewState extends State<GenderView> {
  final _ctrl = TextEditingController();
  String? _gender;
  bool _loading = false;
  String _error = '';

  Future<void> _check() async {
    setState(() {
      _loading = true;
      _error = '';
      _gender = null;
    });
    try {
      final r = await http.get(
        Uri.parse('https://api.genderize.io/?name=${Uri.encodeComponent(_ctrl.text)}'),
      );
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        setState(() => _gender = data['gender']);
      } else {
        setState(() => _error = 'Error en la API');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white;
    Color cardColor = Colors.white;
    IconData icon = Icons.person;
    String label = '';

    if (_gender == 'male') {
      bg = Colors.blue.shade50;
      cardColor = Colors.blue.shade100;
      icon = Icons.male;
      label = 'Masculino';
    } else if (_gender == 'female') {
      bg = Colors.pink.shade50;
      cardColor = Colors.pink.shade100;
      icon = Icons.female;
      label = 'Femenino';
    }

    return AppScaffold(
      title: 'Género',
      body: Container(
        color: bg,
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _ctrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _check,
                        icon: const Icon(Icons.search),
                        label: const Text('Predecir género'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_loading) const Center(child: CircularProgressIndicator()),
              if (_error.isNotEmpty)
                Card(
                  color: Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              if (_gender != null)
                Card(
                  elevation: 6,
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(icon, size: 80, color: Colors.indigo),
                        const SizedBox(height: 12),
                        Text(
                          'Género: $label',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AgeView extends StatefulWidget {
  const AgeView({super.key});
  @override
  State<AgeView> createState() => _AgeViewState();
}

class _AgeViewState extends State<AgeView> {
  final _ctrl = TextEditingController();
  int? _age;
  String _error = '';

  Future<void> _check() async {
    setState(() {
      _error = '';
      _age = null;
    });
    try {
      final r = await http.get(
        Uri.parse('https://api.agify.io/?name=${Uri.encodeComponent(_ctrl.text)}'),
      );
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        setState(() => _age = data['age']);
      } else {
        setState(() => _error = 'Error al obtener la edad');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
  }

  @override
  Widget build(BuildContext context) {
    String img = 'assets/young.jpg';
    String label = '';
    Color bgColor = Colors.white;
    Color cardColor = Colors.blue.shade50;
    IconData icon = Icons.child_care;

    if (_age != null) {
      if (_age! < 18) {
        img = 'assets/young.jpg';
        label = 'Joven';
        bgColor = Colors.orange.shade50;
        cardColor = Colors.orange.shade100;
        icon = Icons.emoji_people;
      } else if (_age! < 60) {
        img = 'assets/adult.jpg';
        label = 'Adulto/a';
        bgColor = Colors.green.shade50;
        cardColor = Colors.green.shade100;
        icon = Icons.man;
      } else {
        img = 'assets/elder.jpg';
        label = 'Anciano/a';
        bgColor = Colors.purple.shade50;
        cardColor = Colors.purple.shade100;
        icon = Icons.elderly;
      }
    }

    return AppScaffold(
      title: 'Edad',
      body: Container(
        color: bgColor,
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _ctrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _check,
                        icon: const Icon(Icons.search),
                        label: const Text('Predecir edad'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_error.isNotEmpty)
                Card(
                  color: Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              if (_age != null) ...[
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, size: 40, color: Colors.indigo),
                            const SizedBox(width: 12),
                            Text(
                              'Edad: $_age años',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Categoría: $label',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            img,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class UniversitiesView extends StatefulWidget {
  const UniversitiesView({super.key});
  @override
  State<UniversitiesView> createState() => _UniversitiesViewState();
}

class _UniversitiesViewState extends State<UniversitiesView> {
  final _ctrl = TextEditingController(text: 'Dominican Republic');
  List _list = [];
  bool _loading = false;
  String _error = '';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
      _list = [];
    });
    try {
      final r = await http.get(Uri.parse(
        'https://adamix.net/proxy.php?country=${Uri.encodeComponent(_ctrl.text)}',
      ));
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        setState(() => _list = data);
      } else {
        setState(() => _error = 'Error al cargar universidades');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Universidades',
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              decoration: const InputDecoration(
                labelText: 'País (en inglés)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.search),
              label: const Text('Buscar'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error.isNotEmpty)
              Card(
                color: Colors.red.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error, style: const TextStyle(color: Colors.red)),
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: _list.length,
                itemBuilder: (_, i) {
                  final u = _list[i];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(u['name'] ?? ''),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dominio: ${(u['domains'] as List?)?.join(', ') ?? ''}'),
                        ],
                      ),
                      trailing: const Icon(Icons.link, color: Colors.indigo),
                      onTap: () {
                        final web = (u['web_pages'] as List?)?.first;
                        if (web != null) launchUrl(Uri.parse(web));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});
  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  Map? _data;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=18.4861&longitude=-69.9312&current_weather=true&daily=temperature_2m_max,temperature_2m_min&timezone=America/Santo_Domingo',
      ));
      if (r.statusCode == 200) {
        setState(() => _data = jsonDecode(r.body));
      } else {
        setState(() => _error = 'Error al cargar el clima');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Clima Santo Domingo',
      body: _data == null
          ? Center(child: _error.isNotEmpty ? Text(_error) : const CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.wb_sunny, size: 40, color: Colors.orange),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_data!['current_weather']['temperature']}°C',
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                              Text('Viento: ${_data!['current_weather']['windspeed']} km/h'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pronóstico 7 días:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: (_data!['daily']['time'] as List).length,
                      itemBuilder: (_, i) => Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Text(_data!['daily']['time'][i]),
                          subtitle: Text(
                            'Max: ${_data!['daily']['temperature_2m_max'][i]}°C  Min: ${_data!['daily']['temperature_2m_min'][i]}°C',
                          ),
                          leading: Icon(
                            i == 0 ? Icons.today : Icons.calendar_today,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class PokemonView extends StatefulWidget {
  const PokemonView({super.key});
  @override
  State<PokemonView> createState() => _PokemonViewState();
}

class _PokemonViewState extends State<PokemonView> {
  final _ctrl = TextEditingController(text: 'pikachu');
  Map? _data;
  String? _cry;
  bool _loading = false;
  String _error = '';
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
      _data = null;
      _cry = null;
    });
    try {
      final r = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon/${_ctrl.text.toLowerCase()}'),
      );
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body);
        setState(() {
          _data = d;
          _cry = d['cries']?['latest'];
        });
      } else {
        setState(() => _error = 'Pokémon no encontrado');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
    setState(() => _loading = false);
  }

  Future<void> _playCry() async {
    if (_cry != null) {
      await _audioPlayer.play(UrlSource(_cry!));
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Pokémon',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre Pokémon',
                        prefixIcon: Icon(Icons.catching_pokemon),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error.isNotEmpty)
              Card(
                color: Colors.red.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            if (_data != null) ...[
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CachedNetworkImage(
                        imageUrl: _data!['sprites']['front_default'] ?? '',
                        height: 180,
                        placeholder: (_, __) => const CircularProgressIndicator(),
                        errorWidget: (_, __, ___) => const Icon(Icons.error),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _data!['name'],
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Experiencia base: ${_data!['base_experience']}'),
                      const SizedBox(height: 8),
                      Text(
                        'Habilidades: ' +
                        (_data!['abilities'] as List)
                            .map((a) => a['ability']['name'])
                            .join(', '),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      if (_cry != null)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.volume_up),
                          label: const Text('Escuchar cry'),
                          onPressed: _playCry,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NewsView extends StatefulWidget {
  const NewsView({super.key});
  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView> {
  List _posts = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final r = await http.get(
        Uri.parse('https://techcrunch.com/wp-json/wp/v2/posts?per_page=3'),
      );
      if (r.statusCode == 200) {
        setState(() => _posts = jsonDecode(r.body));
      } else {
        setState(() => _error = 'Error al cargar noticias');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Noticias WordPress',
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.network(
                                'https://techcrunch.com/wp-content/uploads/2021/08/techcrunch-opengraph-default.png',
                                height: 50,
                                errorBuilder: (_, __, ___) => const Icon(Icons.error),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'TechCrunch',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._posts.map((p) => Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['title']['rendered'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Html(data: p['excerpt']['rendered'] ?? ''),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => launchUrl(Uri.parse(p['link'])),
                                      icon: const Icon(Icons.open_in_new),
                                      label: const Text('Visitar'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
    );
  }
}

class AboutView extends StatelessWidget {
  const AboutView({super.key});
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Acerca de',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.purple],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Card(
            elevation: 20,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            margin: const EdgeInsets.all(20),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 80,
                    backgroundImage: AssetImage('assets/me.jpg'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Leonardo Alexander Ventura Diaz',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Desarrollador de Software',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const Divider(height: 24),
                  _infoRow(Icons.email, '20230548@itla.edu.do'),
                  _infoRow(Icons.phone, '+1 809-714-0548'),
                  _infoRow(Icons.code, 'github.com/elfhotel24'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}