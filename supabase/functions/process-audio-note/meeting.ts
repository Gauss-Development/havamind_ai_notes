/**
 * Meeting-note analysis: prompt, strict JSON schema and tolerant parsing.
 * Pure — HTTP / OpenAI / Supabase I/O stays in index.ts.
 * Contract: .git/team/spec-meetings.md (meeting_summary jsonb).
 */

export const MEETING_TYPES = [
  "work_meeting",
  "pitch",
  "client_meeting",
  "other",
] as const;
export type MeetingType = (typeof MEETING_TYPES)[number];

export type MeetingSummary = {
  meeting_type: MeetingType;
  title: string;
  summary: string;
  takeaways: string[];
  topics: { title: string; points: string[] }[];
  blocks: { title: string; items: string[] }[];
};

export function isMeetingType(v: unknown): v is MeetingType {
  return typeof v === "string" && (MEETING_TYPES as readonly string[]).includes(v);
}

const TYPE_GUIDE = `Meeting types and their extra blocks (block titles in the meeting's language):
- work_meeting — internal team meeting, stand-up, call, 1:1. Blocks: "Decisions"; "Tasks" (each item: who — what — deadline, omit unknown parts); "Open questions".
- pitch — someone presents a product, startup or idea to investors, clients or partners. Blocks: "Questions and objections"; "Listener reaction"; "Next steps".
- client_meeting — conversation with a customer or user: discovery, interview, sales call. Blocks: "Pains and needs"; "Quotes" (verbatim, short); "Next steps".
- other — anything else. No extra blocks (blocks = []).`;

export function buildMeetingSystemPrompt(forcedType: MeetingType | null): string {
  const typeRule = forcedType
    ? `The meeting type is fixed by the user: ${forcedType}. Set meeting_type to "${forcedType}" and use its blocks.`
    : "Detect the meeting type from the transcript. When unsure, use other.";

  return `You turn a meeting transcript into a short guide the participant can read in a minute and forward to others.

${TYPE_GUIDE}

${typeRule}

Rules:
- Write every text in the language of the transcript (Russian stays Russian, English stays English).
- title: 4–10 words naming the meeting's concrete topic or counterpart. No dates, no quotes.
- summary: 3–4 sentences — who met, about what, how it ended.
- takeaways: 3–7 main conclusions and theses, one sentence each, most important first.
- topics: what was discussed, in order, 2–8 topics with 1–5 short points each.
- blocks: only the blocks of the chosen type, in the listed order; drop a block that would be empty.
- Use only what was said. Do not invent names, numbers, deadlines or commitments.
- No markdown inside strings.`;
}

/** OpenAI Structured Outputs schema (strict mode: every key required, no extras). */
export const MEETING_JSON_SCHEMA = {
  name: "meeting_summary",
  strict: true,
  schema: {
    type: "object",
    additionalProperties: false,
    required: ["meeting_type", "title", "summary", "takeaways", "topics", "blocks"],
    properties: {
      meeting_type: { type: "string", enum: [...MEETING_TYPES] },
      title: { type: "string" },
      summary: { type: "string" },
      takeaways: { type: "array", items: { type: "string" } },
      topics: {
        type: "array",
        items: {
          type: "object",
          additionalProperties: false,
          required: ["title", "points"],
          properties: {
            title: { type: "string" },
            points: { type: "array", items: { type: "string" } },
          },
        },
      },
      blocks: {
        type: "array",
        items: {
          type: "object",
          additionalProperties: false,
          required: ["title", "items"],
          properties: {
            title: { type: "string" },
            items: { type: "array", items: { type: "string" } },
          },
        },
      },
    },
  },
} as const;

function str(v: unknown): string {
  return typeof v === "string" ? v.trim() : "";
}

function strList(v: unknown): string[] {
  return Array.isArray(v) ? v.map(str).filter(Boolean) : [];
}

/**
 * Strict mode should already guarantee the shape; this keeps a malformed or
 * truncated reply from writing garbage. A forced type always wins.
 */
export function normalizeMeetingSummary(
  raw: unknown,
  forcedType: MeetingType | null,
): MeetingSummary {
  const o = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
  const type = forcedType ?? (isMeetingType(o.meeting_type) ? o.meeting_type : "other");
  const topics = (Array.isArray(o.topics) ? o.topics : [])
    .map((t) => ({ title: str(t?.title), points: strList(t?.points) }))
    .filter((t) => t.title || t.points.length);
  const blocks = (Array.isArray(o.blocks) ? o.blocks : [])
    .map((b) => ({ title: str(b?.title), items: strList(b?.items) }))
    .filter((b) => b.title && b.items.length);
  return {
    meeting_type: type,
    title: str(o.title),
    summary: str(o.summary),
    takeaways: strList(o.takeaways),
    topics,
    blocks,
  };
}
