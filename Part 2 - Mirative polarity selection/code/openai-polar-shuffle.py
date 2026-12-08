
# -*- coding: utf-8 -*-
"""
Created on Sat Mar 30 21:35:57 2024

@author: Benjamin
"""
import numpy as np
import pandas as pd
import datetime as dt
from openai import OpenAI
client = OpenAI(
    api_key = '',
    organization='',
    project=''
    ) # add info

df = pd.read_csv("stimuli_polar.csv")

model = "" # pick model


def token_to_response(row):
    response = np.nan
    my_str = row["top_response"][:2]
    if my_str == "Su" or my_str == "su" or my_str == " S" or my_str == " s":
        response = "mir"
    if my_str == "Un" or my_str == "un" or my_str == " U" or my_str == " u":
        response = "anti"
    return response


#%% S1 only
def make_query_S1_only(sentence_1, order):
    if order=="regular":
        query = f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Surprisingly,\nChoice: Unsurprisingly,"
    elif order=="reverse":
        query = f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Unsurprisingly,\nChoice: Surprisingly," 
        
    return query
    

def get_model_response_S1_only(row, model, order):
    
    if row["idx"] % 50 == 0:
        print(f"I am working! current_time: {dt.datetime.now()}")
    
    sentence_1 = row["sentence1"]
    query = make_query_S1_only(sentence_1, order)

    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages = [
          {"role": "system", "content": "You are a helpful assistant."},
          {"role": "user", "content": query},
          ]
    )

    return pd.Series({
      'response': completion.choices[0].message.content,
      'log_probs_json': completion.choices[0].logprobs,
      'top_response': completion.choices[0].logprobs.content[0].top_logprobs[0].token,
      'top_response_p': completion.choices[0].logprobs.content[0].top_logprobs[0].logprob
      })


df_reg_S1_only = df.apply(lambda row: get_model_response_S1_only(row, model, order="regular"), axis=1)
df_reg_S1_only.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_reg_S1_only = pd.concat([df, df_reg_S1_only], axis=1)
df_reg_S1_only['condition'] = "regular"

df_rev_S1_only = df.apply(lambda row: get_model_response_S1_only(row, model, order="reverse"), axis=1)
df_rev_S1_only.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_rev_S1_only = pd.concat([df, df_rev_S1_only], axis=1)
df_rev_S1_only['condition'] = "reverse"

df_S1_only = pd.concat((df_reg_S1_only, df_rev_S1_only))
df_S1_only['response'] = df_S1_only.apply(token_to_response, axis=1)
df_S1_only['is_response_correct'] = df_S1_only.apply(lambda row: 1 if row['response'] == row['correct_response'] else 0, axis=1)
df_S1_only["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")
df_S1_only['model'] = model
df_S1_only.to_csv("", index = False) # save

print(f"S1 mean = {np.mean(df_S1_only['is_response_correct'])}")

#%% S2 only

def make_query_S2_only(sentence_2, order):
    if order=="regular":
        query = f"Please select the more natural sentence from the multiple choice list. Respond with the text of your choice only.\nChoice: Surprisingly, {sentence_2}\nChoice: Unsurprisingly, {sentence_2}"
    elif order=="reverse":
        query = f"Please select the more natural sentence from the multiple choice list. Respond with the text of your choice only.\nChoice: Unsurprisingly, {sentence_2}\nChoice: Surprisingly, {sentence_2}"
        
    return query


def get_model_response_S2_only(row, model, order):
    
    if row["idx"] % 50 == 0:
        print(f"I am working! current_time: {dt.datetime.now()}")
    
    sentence_2 = row["sentence2_uncap"]
    query = make_query_S2_only(sentence_2, order)

    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages = [
          {"role": "system", "content": "You are a helpful assistant."},
          {"role": "user", "content": query},
          ]
    )

    return pd.Series({
      'response': completion.choices[0].message.content,
      'log_probs_json': completion.choices[0].logprobs,
      'top_response': completion.choices[0].logprobs.content[0].top_logprobs[0].token,
      'top_response_p': completion.choices[0].logprobs.content[0].top_logprobs[0].logprob
      })


df_reg_S2_only = df.apply(lambda row: get_model_response_S2_only(row, model, order="regular"), axis=1)
df_reg_S2_only.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_reg_S2_only = pd.concat([df, df_reg_S2_only], axis=1)
df_reg_S2_only['condition'] = "regular"

df_rev_S2_only = df.apply(lambda row: get_model_response_S2_only(row, model, order="reverse"), axis=1)
df_rev_S2_only.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_rev_S2_only = pd.concat([df, df_rev_S2_only], axis=1)
df_rev_S2_only['condition'] = "reverse"

df_S2_only = pd.concat((df_reg_S2_only, df_rev_S2_only))
df_S2_only['response'] = df_S2_only.apply(token_to_response, axis=1)
df_S2_only['is_response_correct'] = df_S2_only.apply(lambda row: 1 if row['response'] == row['correct_response'] else 0, axis=1)
df_S2_only["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")
df_S2_only['model'] = model
df_S2_only.to_csv("", index = False) # save

print(f"S2 mean = {np.mean(df_S2_only['is_response_correct'])}")


#%% shuffle
def permute_column_A(group, seed):
    permuted_values = group['sentence1'].sample(frac=1, random_state=seed).values
    group['sentence1_perm'] = permuted_values
    return group

df = df.groupby('label', group_keys=False).apply(permute_column_A, seed=42)


def make_query_shuffle(sentence_1, sentence_2, order):
    if order=="regular":
        query = f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Surprisingly, {sentence_2}\nChoice: Unsurprisingly, {sentence_2}"
    elif order=="reverse":
        query = f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Unsurprisingly, {sentence_2}\nChoice: Surprisingly, {sentence_2}"
        
    return query


def get_model_response_shuffle(row, model, order):
    
    if row["idx"] % 50 == 0:
        print(f"I am working! current_time: {dt.datetime.now()}")
    
    sentence_1 = row["sentence1_perm"] 
    sentence_2 = row["sentence2_uncap"]
    query = make_query_shuffle(sentence_1, sentence_2, order)

    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages = [
          {"role": "system", "content": "You are a helpful assistant."},
          {"role": "user", "content": query},
          ]
    )

    return pd.Series({
      'response': completion.choices[0].message.content,
      'log_probs_json': completion.choices[0].logprobs,
      'top_response': completion.choices[0].logprobs.content[0].top_logprobs[0].token,
      'top_response_p': completion.choices[0].logprobs.content[0].top_logprobs[0].logprob
      })

df_reg_shuffle = df.apply(lambda row: get_model_response_shuffle(row, model, order="regular"), axis=1)
df_reg_shuffle.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_reg_shuffle = pd.concat([df, df_reg_shuffle], axis=1)
df_reg_shuffle['condition'] = "regular"

df_rev_shuffle = df.apply(lambda row: get_model_response_shuffle(row, model, order="reverse"), axis=1)
df_rev_shuffle.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_rev_shuffle = pd.concat([df, df_rev_shuffle], axis=1)
df_rev_shuffle['condition'] = "reverse"

df_shuffle = pd.concat((df_reg_shuffle, df_rev_shuffle))
df_shuffle['response'] = df_shuffle.apply(token_to_response, axis=1)
df_shuffle['is_response_correct'] = df_shuffle.apply(lambda row: 1 if row['response'] == row['correct_response'] else 0, axis=1)
df_shuffle["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")
df_shuffle['model'] = model
df_shuffle.to_csv("", index = False) # save

print(f"shuffle mean = {np.mean(df_shuffle['is_response_correct'])}")
