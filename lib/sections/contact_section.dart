import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../widgets/brand_avatar.dart';
import '../widgets/animated/scroll_linked.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/buttons.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';

/// Contact details plus a validated message form.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);

    return SectionShell(
      id: 'contact',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Contact',
            title: "Let's build something",
            accent: 'something',
            subtitle: PortfolioData.contactPitch,
          ),
          const SizedBox(height: 44),
          if (compact)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ContactDetails(),
                SizedBox(height: 26),
                ContactForm(),
              ],
            )
          else
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 5, child: _ContactDetails()),
                SizedBox(width: 32),
                Expanded(flex: 7, child: ContactForm()),
              ],
            ),
        ],
      ),
    );
  }
}

/// Coral "Let's talk" panel: photo, availability, every way to reach me as
/// white glass rows, and the usual response time.
class _ContactDetails extends StatelessWidget {
  const _ContactDetails();

  @override
  Widget build(BuildContext context) {
    // Social rows whose URL has not been filled in are dropped rather than
    // shown as dead links.
    final List<ContactChannel> channels = PortfolioData.contactChannels
        .where((ContactChannel c) => c.isTappable || c.label == 'Location')
        .toList(growable: false);
    final bool mobile = Responsive.isMobile(context);

    return RevealOnScroll(
      offsetX: mobile ? 0 : -40,
      offsetY: mobile ? 28 : 0,
      child: ScrollLinked(
        builder: (BuildContext context, double t, Widget? child) {
          final double swing = t.clamp(-1.0, 1.0);
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment(-1 + swing * 0.8, -1),
                end: Alignment(1 - swing * 0.8, 1),
                colors: const <Color>[
                  AppColors.brand,
                  Color(0xFFF4573D),
                  AppColors.brandAccent,
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.brand.withValues(alpha: 0.3),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: <Widget>[
              Positioned(
                right: -60,
                top: -60,
                width: 220,
                height: 220,
                child: IgnorePointer(
                  child: SvgPicture.asset(
                    'assets/decor/rings.svg',
                    colorFilter: ColorFilter.mode(
                      Colors.white.withValues(alpha: 0.18),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(mobile ? 22 : 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const BrandAvatar(size: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                PortfolioData.name,
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: <Widget>[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.accentMint,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'Available for new work',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withValues(alpha: 0.9),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          const TextSpan(text: "Let's "),
                          TextSpan(
                            text: 'talk',
                            style: TextStyle(
                              fontFamily: 'InstrumentSerif',
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w400,
                              fontSize: mobile ? 40 : 48,
                              color: const Color(0xFFFFF1E6),
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w700,
                        fontSize: mobile ? 34 : 40,
                        height: 1.1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pick whatever is easiest for you. I am happy to jump '
                      'on a call.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        height: 1.55,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (int i = 0; i < channels.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ChannelTile(channel: channels[i]),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'I usually reply within 24 hours on working days.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({required this.channel});

  final ContactChannel channel;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      enabled: channel.isTappable,
      onTap: channel.isTappable
          ? () => Launcher.open(context, channel.url)
          : null,
      builder: (BuildContext context, bool hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: hovered ? 0.26 : 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: hovered ? 0.7 : 0.3),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Icon(channel.icon, size: 18, color: AppColors.brand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      channel.label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      channel.value,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (channel.isTappable)
                AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  offset: Offset(hovered ? 0.25 : 0, 0),
                  child: const Icon(
                    Icons.arrow_outward_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Validated message form.
///
/// The site is a static Flutter Web build with no server behind it, so a valid
/// submission composes a pre-filled email and hands it to the visitor's mail
/// client. Nothing is silently dropped — the visitor always ends up with a
/// message they can see and send.
class ContactForm extends StatefulWidget {
  const ContactForm({super.key});

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _message = TextEditingController();

  /// Validation errors only appear after the first submit attempt, so the form
  /// does not shout at someone who is still typing.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  String? _validateName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your name.';
    if (v.length < 2) return 'That name looks too short.';
    return null;
  }

  String? _validateEmail(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your email address.';
    if (!_emailPattern.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  String? _validateSubject(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Please add a subject.';
    if (v.length < 3) return 'Add a little more detail.';
    return null;
  }

  String? _validateMessage(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Please write a message.';
    if (v.length < 20) {
      return 'A few more words would help — at least 20 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _sending = true);

    final String body = <String>[
      _message.text.trim(),
      '',
      '—',
      'From: ${_name.text.trim()}',
      'Reply to: ${_email.text.trim()}',
      'Sent from the portfolio contact form',
    ].join('\n');

    final bool opened = await Launcher.open(
      context,
      Launcher.mailTo(
        address: PortfolioData.email,
        subject: _subject.text.trim(),
        body: body,
      ),
    );

    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = opened;
    });

    if (opened) {
      _formKey.currentState?.reset();
      _name.clear();
      _email.clear();
      _subject.clear();
      _message.clear();
      setState(() => _autovalidate = AutovalidateMode.disabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isMobile(context);

    return RevealOnScroll(
      delay: const Duration(milliseconds: 100),
      child: GlassCard(
        interactive: false,
        padding: EdgeInsets.all(compact ? 22 : 32),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Send me a message',
                style: theme.textTheme.headlineSmall?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                'Fill this in and your email client opens with the message '
                'ready to send.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              if (compact) ...<Widget>[
                _Field(
                  controller: _name,
                  label: 'Your name',
                  hint: 'Jane Doe',
                  icon: Icons.person_outline_rounded,
                  validator: _validateName,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _email,
                  label: 'Email address',
                  hint: 'jane@company.com',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  textInputAction: TextInputAction.next,
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _Field(
                        controller: _name,
                        label: 'Your name',
                        hint: 'Jane Doe',
                        icon: Icons.person_outline_rounded,
                        validator: _validateName,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _Field(
                        controller: _email,
                        label: 'Email address',
                        hint: 'jane@company.com',
                        icon: Icons.alternate_email_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              _Field(
                controller: _subject,
                label: 'Subject',
                hint: 'Flutter Developer role at …',
                icon: Icons.subject_rounded,
                validator: _validateSubject,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              _Field(
                controller: _message,
                label: 'Message',
                hint: 'Tell me about the role, the product, or the problem…',
                icon: Icons.chat_bubble_outline_rounded,
                validator: _validateMessage,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  PrimaryButton(
                    label: 'Send Message',
                    icon: Icons.send_rounded,
                    isBusy: _sending,
                    onPressed: _sending ? null : _submit,
                  ),
                  const SizedBox(width: 14),
                  if (_sent)
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: Color(0xFF2DD4A7),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Opened in your email app.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF2DD4A7),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: 12,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: maxLines == 1
                ? Icon(icon, size: 18)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 74),
                    child: Icon(icon, size: 18),
                  ),
          ),
        ),
      ],
    );
  }
}
