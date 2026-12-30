// THIS IS A NOVA SECTOR UI FILE
// import { type ReactNode, useState } from 'react'; // FLUFFY FRONTIER EDIT - FLAVOR MARKUP: ReactNode is no longer needed, formatURLs was removed. ORIGINAL: import { type ReactNode, useState } from 'react';
import { useState } from 'react';
import { Button, ByondUi, Section, Stack } from 'tgui-core/components';

import { resolveAsset } from '../../assets';
import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { renderFlavorText } from '../FlavorText'; // FLUFFY FRONTIER ADDITION - FLAVOR MARKUP: shared renderer that sanitizes parser output with DOMPurify
import type { ExaminePanelData } from './data';

export function ExaminePanel(props) {
  const { data } = useBackend<ExaminePanelData>();
  const {
    character_name,
    assigned_map,
    flavor_text,
    flavor_text_nsfw,
    ooc_notes,
    ooc_notes_nsfw,
    custom_species,
    custom_species_lore,
    headshot,
    nova_star_status,
    ideal_antag_optin_status,
    current_antag_optin_status,
    ideal_conflict_optin_status,
    current_conflict_optin_status,
    antag_opt_in_colors,
    conflict_opt_in_colors,
  } = data;
  const [oocNotesIndex, setOocNotesIndex] = useState('SFW');
  const [flavorTextIndex, setFlavorTextIndex] = useState('SFW');
  return (
    <Window title={character_name} width={900} height={670} theme="ntos">
      <Window.Content>
        <Stack fill>
          <Stack.Item width="30%">
            {!headshot ? (
              <Section fill title="Character Preview">
                <ByondUi
                  height="100%"
                  width="100%"
                  className="ExaminePanel__map"
                  params={{
                    id: assigned_map,
                    type: 'map',
                  }}
                />
              </Section>
            ) : (
              <>
                <Section height="310px" title="Character Preview">
                  <ByondUi
                    height="260px"
                    width="100%"
                    className="ExaminePanel__map"
                    params={{
                      id: assigned_map,
                      type: 'map',
                    }}
                  />
                </Section>
                <Section height="310px" title="Headshot">
                  <img
                    src={resolveAsset(headshot)}
                    height="250px"
                    width="250px"
                  />
                </Section>
              </>
            )}
          </Stack.Item>
          <Stack.Item grow>
            <Stack fill vertical>
              <Stack.Item grow>
                <Section
                  scrollable
                  fill
                  preserveWhitespace
                  title="Flavor Text"
                  buttons={
                    <>
                      <Button
                        selected={flavorTextIndex === 'SFW'}
                        bold={flavorTextIndex === 'SFW'}
                        onClick={() => setFlavorTextIndex('SFW')}
                        textAlign="center"
                        width="150px"
                      >
                        SFW
                      </Button>
                      <Button
                        selected={flavorTextIndex === 'NSFW'}
                        disabled={!flavor_text_nsfw}
                        bold={flavorTextIndex === 'NSFW'}
                        onClick={() => setFlavorTextIndex('NSFW')}
                        textAlign="center"
                        width="150px"
                      >
                        NSFW
                      </Button>
                    </>
                  }
                >
                  {/* FLUFFY FRONTIER REMOVAL START - FLAVOR MARKUP: both lines below are replaced by renderFlavorText() */}
                  {/* {flavorTextIndex === 'SFW' && formatURLs(flavor_text)} */}
                  {/* {flavorTextIndex === 'NSFW' && formatURLs(flavor_text_nsfw)} */}
                  {/* FLUFFY FRONTIER REMOVAL END */}
                  {/* FLUFFY FRONTIER ADDITION START - FLAVOR MARKUP: renderFlavorText() replaces the old formatURLs() helper */}
                  {flavorTextIndex === 'SFW' && renderFlavorText(flavor_text)}
                  {flavorTextIndex === 'NSFW' && renderFlavorText(flavor_text_nsfw)}
                  {/* FLUFFY FRONTIER ADDITION END */}
                </Section>
              </Stack.Item>
              <Stack.Item grow>
                <Stack fill>
                  <Stack.Item grow basis={0}>
                    <Section
                      scrollable
                      fill
                      title="OOC Notes"
                      preserveWhitespace
                      buttons={
                        <>
                          <Button
                            selected={oocNotesIndex === 'SFW'}
                            bold={oocNotesIndex === 'SFW'}
                            onClick={() => setOocNotesIndex('SFW')}
                            textAlign="center"
                            minWidth="60px"
                          >
                            SFW
                          </Button>
                          <Button
                            selected={oocNotesIndex === 'NSFW'}
                            disabled={!ooc_notes_nsfw}
                            bold={oocNotesIndex === 'NSFW'}
                            onClick={() => setOocNotesIndex('NSFW')}
                            textAlign="center"
                            minWidth="60px"
                          >
                            NSFW
                          </Button>
                        </>
                      }
                    >
                      {!!nova_star_status && (
                        <Stack.Item mb="8px">
                          <span
                            style={{
                              color: 'gold',
                              fontWeight: 'bold',
                            }}
                          >
                            {/* FLUFFY FORONTIER EDIT START - ORIGINAL: Nova Star! ⭐*/}
                            Player is a Veteran.
                            {/* FLUFFY FORONTIER EDIT END */}
                          </span>
                        </Stack.Item>
                      )}
                      {oocNotesIndex === 'SFW' && (
                        <Stack.Item>
                          {ideal_antag_optin_status && (
                            <Stack.Item>
                              Dynamic Opt-In:{' '}
                              <span
                                style={{
                                  fontWeight: 'bold',
                                  color:
                                    antag_opt_in_colors[
                                      current_antag_optin_status
                                    ],
                                }}
                              >
                                {current_antag_optin_status}
                              </span>
                              {'\n'}
                            </Stack.Item>
                          )}
                          {ideal_conflict_optin_status && (
                            <Stack.Item>
                              Conflict Opt-In:{' '}
                              <span
                                style={{
                                  fontWeight: 'bold',
                                  color:
                                    conflict_opt_in_colors[
                                      current_conflict_optin_status
                                    ],
                                }}
                              >
                                {current_conflict_optin_status}
                              </span>
                              {'\n\n'}
                            </Stack.Item>
                          )}
                          {/* FLUFFY FRONTIER REMOVAL START - FLAVOR MARKUP: the lines below are replaced by renderFlavorText() */}
                          {/* {formatURLs(ooc_notes)} */}
                          {/* {oocNotesIndex === 'NSFW' && formatURLs(ooc_notes_nsfw)} */}
                          {/* FLUFFY FRONTIER REMOVAL END */}
                          {/* FLUFFY FRONTIER ADDITION START - FLAVOR MARKUP: renderFlavorText() replaces the old formatURLs() helper */}
                          {renderFlavorText(ooc_notes)}
                        </Stack.Item>
                      )}
                      {oocNotesIndex === 'NSFW' && renderFlavorText(ooc_notes_nsfw)}
                      {/* FLUFFY FRONTIER ADDITION END */}
                    </Section>
                  </Stack.Item>
                  <Stack.Item grow basis={0}>
                    <Section
                      scrollable
                      fill
                      preserveWhitespace
                      title={
                        custom_species
                          ? `Species: ${custom_species}`
                          : 'No Custom Species!'
                      }
                    >
                      {/* FLUFFY FRONTIER REMOVAL START - FLAVOR MARKUP: the line below is replaced by renderFlavorText() */}
                      {/* {custom_species ? formatURLs(custom_species_lore) : 'Just a normal space dweller.'} */}
                      {/* FLUFFY FRONTIER REMOVAL END */}
                      {/* FLUFFY FRONTIER ADDITION START - FLAVOR MARKUP: renderFlavorText() replaces the old formatURLs() helper */}
                      {custom_species
                        ? renderFlavorText(custom_species_lore)
                        : 'Just a normal space dweller.'}
                      {/* FLUFFY FRONTIER ADDITION END */}
                    </Section>
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
}
