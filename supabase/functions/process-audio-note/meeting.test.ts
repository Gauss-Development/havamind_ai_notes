import { assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import {
  buildMeetingSystemPrompt,
  isMeetingType,
  MEETING_JSON_SCHEMA,
  MEETING_TYPES,
  normalizeMeetingSummary,
} from "./meeting.ts";

Deno.test("normalize keeps a well-formed reply", () => {
  const raw = {
    meeting_type: "pitch",
    title: " Питч Acme ",
    summary: "Кратко.",
    takeaways: ["a", "b"],
    topics: [{ title: "Цена", points: ["дорого"] }],
    blocks: [{ title: "Следующие шаги", items: ["созвон"] }],
  };
  assertEquals(normalizeMeetingSummary(raw, null), {
    meeting_type: "pitch",
    title: "Питч Acme",
    summary: "Кратко.",
    takeaways: ["a", "b"],
    topics: [{ title: "Цена", points: ["дорого"] }],
    blocks: [{ title: "Следующие шаги", items: ["созвон"] }],
  });
});

Deno.test("normalize survives garbage and drops empty parts", () => {
  const out = normalizeMeetingSummary(
    {
      meeting_type: "standup",
      takeaways: ["", 5, "ok"],
      topics: "x",
      blocks: [{ title: "Решения", items: [] }, { title: "", items: ["x"] }],
    },
    null,
  );
  assertEquals(out, {
    meeting_type: "other",
    title: "",
    summary: "",
    takeaways: ["ok"],
    topics: [],
    blocks: [],
  });
  assertEquals(normalizeMeetingSummary(null, null).meeting_type, "other");
});

Deno.test("forced type wins over the model's choice", () => {
  const out = normalizeMeetingSummary({ meeting_type: "pitch" }, "work_meeting");
  assertEquals(out.meeting_type, "work_meeting");
  assertStringIncludes(buildMeetingSystemPrompt("client_meeting"), 'meeting_type to "client_meeting"');
  assertStringIncludes(buildMeetingSystemPrompt(null), "Detect the meeting type");
});

Deno.test("schema enum matches the type list and the DB check", () => {
  assertEquals(MEETING_JSON_SCHEMA.schema.properties.meeting_type.enum, [...MEETING_TYPES]);
  assertEquals(isMeetingType("client_meeting"), true);
  assertEquals(isMeetingType("founder_pitch"), false);
});
